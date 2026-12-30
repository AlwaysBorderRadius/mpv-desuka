-- subsdb.lua — carga automática de subtítulos externos desde SubsDB.
--
-- Fuente de identidad:
--   1. %TEMP%\subsdb-seanime-context.json (plugin de Seanime: mediaId +
--      episodio; cubre streaming y archivos locales lanzados por Seanime).
--   2. Fallback local sin Seanime: carpeta/título contra title_index +
--      episodio sacado del nombre del archivo.
--
-- El índice compacto (out/mpv/index.json) lo genera SubsDB en cada build.
-- La selección activa la decide mpv según mpv.conf (slang/perfiles); este
-- script solo añade pistas externas y re-dispara la selección nativa.

local mp = require("mp")
local msg = require("mp.msg")
local utils = require("mp.utils")
local options = require("mp.options")

local SUBSDB_MARKER = "SubsDB · "
local CONTEXT_FILE_NAME = "subsdb-seanime-context.json"
local is_win = package.config:sub(1, 1) == "\\"

local function default_opts()
    return {
        enabled = true,
        index = "D:\\Docs\\PROYECTOS\\SubsDB\\out\\mpv\\index.json",
        languages = "es-ES,es-419,en",
        versions = "BD,TV",
        include_official = true,
        include_fansubs = true,
        notify = true,
        language = "auto",
    }
end

local opts = default_opts()
local opt_languages = {}
local opt_versions = {}
local current_lang = "es"

local STRINGS = {
    es = {
        index_unconfigured = "índice de SubsDB no configurado",
        index_missing = "no existe el índice: %s",
        index_open = "no se pudo abrir el índice: %s",
        index_invalid = "índice inválido: %s",
        index_no_root = "índice sin library_root",
        index_unavailable = "índice no disponible",
        loaded = "SubsDB · %s %s — %d pista(s) cargadas",
        no_candidates = "SubsDB · sin subtítulos para %s %s con los filtros configurados",
        not_in_library = "SubsDB · sin subtítulos para %s (no está en la biblioteca)",
        episode_unmapped = "SubsDB · sin subtítulos para %s episodio %s",
        no_match = "SubsDB · sin coincidencia para %s",
    },
    en = {
        index_unconfigured = "index not configured",
        index_missing = "index not found: %s",
        index_open = "could not open index: %s",
        index_invalid = "invalid index: %s",
        index_no_root = "index missing library_root",
        index_unavailable = "index unavailable",
        loaded = "SubsDB · %s %s — %d track(s) loaded",
        no_candidates = "SubsDB · no subtitles for %s %s with the current filters",
        not_in_library = "SubsDB · no subtitles for %s (not in the library)",
        episode_unmapped = "SubsDB · no subtitles for %s episode %s",
        no_match = "SubsDB · no match for %s",
    },
}

local function tr(key, ...)
    local table_lang = STRINGS[current_lang] or STRINGS.es
    local fmt = table_lang[key] or STRINGS.es[key] or key
    if select("#", ...) > 0 then
        return string.format(fmt, ...)
    end
    return fmt
end

local function read_modernx_language()
    local path = mp.find_config_file("script-opts/modernx.conf")
    if path == nil then
        local dir = mp.get_script_directory()
        if dir == nil or dir == "" then return "en" end
        path = utils.join_path(dir, "../script-opts/modernx.conf")
    end
    local fh = io.open(path, "r")
    if not fh then return "en" end
    local raw = fh:read("*a")
    fh:close()
    if not raw then return "en" end
    local lang = "en"
    for line in raw:gmatch("[^\r\n]+") do
        local val = line:match("^%s*language%s*=%s*(%S+)")
        if val ~= nil then
            val = val:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1"):lower()
            lang = val
        end
    end
    return lang
end

local function resolve_language()
    local wanted = tostring(opts.language or "auto"):lower():gsub("^%s+", ""):gsub("%s+$", "")
    wanted = wanted:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1")
    if wanted == "es" or wanted == "en" then return wanted end
    local modernx_lang = read_modernx_language()
    if modernx_lang then
        if modernx_lang:sub(1, 2) == "es" then return "es" end
        if modernx_lang:sub(1, 2) == "en" then return "en" end
    end
    return "en"
end

local function split_csv(value)
    local out = {}
    for part in tostring(value or ""):gmatch("[^,]+") do
        local s = part:gsub("^%s+", ""):gsub("%s+$", "")
        if s ~= "" then
            out[#out + 1] = s
        end
    end
    return out
end

local function parse_bool(value, default)
    if type(value) == "boolean" then return value end
    if type(value) == "number" then return value ~= 0 end
    if type(value) == "string" then
        local s = value:lower():gsub("%s+", "")
        if s == "yes" or s == "true" or s == "1" or s == "on" then return true end
        if s == "no" or s == "false" or s == "0" or s == "off" then return false end
    end
    return default
end

local function read_opts()
    local o = default_opts()
    pcall(options.read_options, o, "subsdb")
    o.enabled = parse_bool(o.enabled, true)
    o.include_official = parse_bool(o.include_official, true)
    o.include_fansubs = parse_bool(o.include_fansubs, true)
    o.notify = parse_bool(o.notify, true)
    o.index = tostring(o.index or "")
    o.languages = tostring(o.languages or "")
    o.versions = tostring(o.versions or "")
    local lang_opt = tostring(o.language or "auto"):lower():gsub("^%s+", ""):gsub("%s+$", "")
    lang_opt = lang_opt:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1")
    if lang_opt ~= "auto" and lang_opt ~= "es" and lang_opt ~= "en" then
        msg.warn("[subsdb] language inválido ('" .. lang_opt .. "'); usando auto")
        lang_opt = "auto"
    end
    o.language = lang_opt
    opts = o
    current_lang = resolve_language()
    opt_languages = split_csv(o.languages)
    opt_versions = split_csv(o.versions)
    if #opt_languages == 0 then
        msg.warn("[subsdb] languages vacío: no se cargarán pistas")
    end
    if #opt_versions == 0 then
        msg.warn("[subsdb] versions vacío: no se cargarán pistas")
    end
    return o
end

-- ---------------------------------------------------------------------------
-- Utilidades de texto/rutas
-- ---------------------------------------------------------------------------

local function expand_path(path)
    if type(path) ~= "string" or path == "" then return path end
    local ok, res = pcall(mp.command_native, { "expand-path", path })
    if ok and type(res) == "string" and res ~= "" then return res end
    return path
end

local function url_decode(s)
    return (tostring(s or ""):gsub("%%(%x%x)", function(h)
        return string.char(tonumber(h, 16))
    end))
end

local function basename_raw(path)
    local s = tostring(path or "")
    s = s:gsub("[?#].*$", "")
    s = url_decode(s)
    local base = s:match("([^\\/]+)$")
    return base or s
end

local function norm_filename(path)
    return basename_raw(path):lower()
end

local function norm_fullpath(path)
    local s = tostring(path or ""):gsub("/", "\\"):gsub("\\+", "\\")
    return s:lower()
end

local function abs_local_path(path)
    local s = tostring(path or "")
    if s:find("://", 1, true) then return s end
    if s:match("^%a:[/\\]") or s:match("^[/\\]") then return s end
    local wd = mp.get_property("working-directory")
    if wd and wd ~= "" then
        local ok, joined = pcall(utils.join_path, wd, s)
        if ok and type(joined) == "string" then return joined end
    end
    return s
end

-- Misma normalización que subsdb/mpv_index.py: ASCII alfanumérico en
-- minúsculas, resto de ASCII a espacio, bytes >= 128 descartados.
local function normalize_title(value)
    local s = tostring(value or "")
    local out = {}
    for i = 1, #s do
        local b = s:byte(i)
        if b >= 65 and b <= 90 then
            out[#out + 1] = string.char(b + 32)
        elseif (b >= 97 and b <= 122) or (b >= 48 and b <= 57) then
            out[#out + 1] = string.char(b)
        elseif b < 128 then
            out[#out + 1] = " "
        end
    end
    local t = table.concat(out):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    return t
end

local function parse_episode_number(value)
    local s = tostring(value or "")
    if s == "" then return nil end
    s = s:gsub("%.[%w]+$", "")
    local n
    n = s:match("[Ss]%d+[Ee](%d+)")
    if not n then n = s:match("^%s*(%d%d?)[xX](%d%d?)%f[%D]") end
    if not n then
        local _season, ep = s:match("[%s_%-%.%[%(](%d%d?)[xX](%d%d?)%f[%D]")
        if ep then n = ep end
    end
    if not n then n = s:match("[Ss]eason%s*%d+%s*[Ee]pisode%s*(%d+)") end
    if not n then n = s:match("[Ee][Pp]%s*0*(%d+)") end
    if not n then n = s:match("[%s_%-%.%[%(][Ee]0*(%d+)%f[%D]") end
    if not n then n = s:match("%s%-%s*0*(%d+)%f[%D]") end
    if not n then n = s:match("%s*%-%s*0*(%d+)%f[%D]") end
    if not n then
        local _pre, ep = s:match("([^%d])%.%s*0*(%d+)%f[%D]")
        if ep then n = ep end
    end
    if not n then n = s:match("%[0*(%d+)%]") end
    if not n then n = s:match("#0*(%d+)") end
    if not n then n = s:match("%s0*(%d+)%s*%[") end
    if not n then n = s:match("%s0*(%d+)%s*$") end
    if not n then n = s:match("^%s*0*(%d+)%s*$") end
    if not n then return nil end
    local num = tonumber(n)
    if not num or num <= 0 or num > 999 then return nil end
    return num
end

-- ---------------------------------------------------------------------------
-- Toast (ModernX; fallback OSD)
-- ---------------------------------------------------------------------------

local modernx_probe = nil
local function modernx_available()
    if modernx_probe == true then return true end
    local ok, list = pcall(mp.get_property_native, "script-list")
    if ok and type(list) == "table" then
        for _, s in ipairs(list) do
            local n = type(s) == "table" and (s.name or s.path) or s
            if type(n) == "string" and n:find("modernx", 1, true) then
                modernx_probe = true
                return true
            end
        end
    end
    -- mpv no expone script-list en algunas builds: los bindings de ModernX
    -- (script-binding modernx/...) sí aparecen en input-bindings.
    local okb, bindings = pcall(mp.get_property_native, "input-bindings")
    if okb and type(bindings) == "table" then
        for _, b in ipairs(bindings) do
            local cmd = type(b) == "table" and tostring(b.cmd or "") or ""
            if cmd:find("modernx", 1, true) then
                modernx_probe = true
                return true
            end
        end
    end
    return false
end

local function ui_toast(text, kind, ms, badges_spec, badges_text)
    if not opts.notify then return end
    text = tostring(text or "")
    kind = kind or "info"
    ms = tonumber(ms) or 5000
    if modernx_available() then
        if badges_spec and badges_spec ~= "" then
            mp.commandv(
                "script-message-to", "modernx", "modernx-toast-langs",
                kind, "subsdb", text, badges_spec, tostring(math.floor(ms))
            )
        else
            mp.commandv(
                "script-message-to", "modernx", "modernx-toast",
                kind, "subsdb", text, tostring(math.floor(ms))
            )
        end
    else
        local plain = text
        if badges_text and badges_text ~= "" then
            plain = plain .. "\n" .. badges_text
        end
        mp.osd_message(plain, ms / 1000)
    end
end

-- ---------------------------------------------------------------------------
-- Índice compacto
-- ---------------------------------------------------------------------------

local index_cache = nil

local function load_index(force)
    if not opts.index or opts.index == "" then
        return nil, tr("index_unconfigured")
    end
    local path = expand_path(opts.index)
    local info = utils.file_info(path)
    if not info or info.is_dir then
        return nil, tr("index_missing", tostring(path))
    end
    local sig = tostring(info.mtime or "") .. ":" .. tostring(info.size or "")
    if not force and index_cache and index_cache.path == path and index_cache.sig == sig then
        return index_cache.data
    end
    local fh = io.open(path, "rb")
    if not fh then return nil, tr("index_open", tostring(path)) end
    local raw = fh:read("*a")
    fh:close()
    local data, err = utils.parse_json(raw)
    if type(data) ~= "table" or type(data.works) ~= "table" then
        return nil, tr("index_invalid", tostring(err or "works"))
    end
    if type(data.library_root) ~= "string" or data.library_root == "" then
        return nil, tr("index_no_root")
    end
    index_cache = { path = path, sig = sig, data = data }
    return data
end

-- ---------------------------------------------------------------------------
-- Contexto de Seanime
-- ---------------------------------------------------------------------------

local function context_path()
    -- Mismo orden que os.TempDir() de Go en Windows (TMP antes que TEMP).
    local temp = os.getenv("TMP") or os.getenv("TEMP")
    if not temp or temp == "" then return nil end
    return utils.join_path(temp, CONTEXT_FILE_NAME)
end

local function read_context()
    local path = context_path()
    if not path then return nil end
    local fh = io.open(path, "rb")
    if not fh then return nil end
    local raw = fh:read("*a")
    fh:close()
    local data, err = utils.parse_json(raw)
    if type(data) ~= "table" then
        if raw and raw ~= "" then
            msg.verbose("[subsdb] contexto inválido: " .. tostring(err))
        end
        return nil
    end
    local ts = tonumber(data.ts) or 0
    local now = os.time()
    if ts > 0 and (now - ts > 300 or ts - now > 120) then
        return nil
    end
    return data
end

local function context_matches(data, path, is_url)
    if type(data) ~= "table" then return false end
    local ctx_path = tostring(data.filepath or "")
    local ctx_file = tostring(data.filename or "")
    if not is_url and ctx_path ~= "" and not ctx_path:find("://", 1, true) then
        -- Para archivos locales con filepath en el contexto, la ruta completa
        -- manda: evita que "ShowA/01.mkv" herede el contexto de "ShowB/01.mkv".
        return norm_fullpath(abs_local_path(path)) == norm_fullpath(ctx_path)
    end
    local pb = norm_filename(path)
    if pb == "" then return false end
    if ctx_file ~= "" and norm_filename(ctx_file) == pb then return true end
    if ctx_path ~= "" and norm_filename(ctx_path) == pb then return true end
    return false
end

-- ---------------------------------------------------------------------------
-- Resolución obra/episodio
-- ---------------------------------------------------------------------------

local function single_episode_key(work)
    local eps = work and work.episodes or nil
    if type(eps) ~= "table" then return nil end
    local only, count = nil, 0
    for key, _ in pairs(eps) do
        only = key
        count = count + 1
    end
    if count == 1 then return only end
    return nil
end

local function code_for_number(work, n)
    if not work or type(work.episodes) ~= "table" then return nil end
    local eps = work.episodes
    if type(n) == "number" and n > 0 then
        local fmt = string.upper(tostring(work.format or ""))
        if fmt == "MOVIE" then
            if eps["Movie"] then return "Movie" end
        else
            local prefixes
            if fmt == "OVA" then
                prefixes = { "OVA", "E", "SP" }
            elseif fmt == "SPECIAL" then
                prefixes = { "SP", "OVA", "E" }
            else
                prefixes = { "E", "OVA", "SP" }
            end
            for _, pre in ipairs(prefixes) do
                local c1 = string.format("%s%02d", pre, n)
                if eps[c1] then return c1 end
                local c2 = pre .. tostring(n)
                if eps[c2] then return c2 end
                for key, _ in pairs(eps) do
                    local digits = key:match("^" .. pre .. "0*(%d+)$")
                    if digits and tonumber(digits) == n then return key end
                end
            end
        end
        local fmt = string.upper(tostring(work.format or ""))
        -- Códigos raros de un único episodio (p. ej. SP01-SP04): solo si el
        -- código contiene realmente el número pedido.
        local only = single_episode_key(work)
        if only and fmt ~= "TV" and fmt ~= "ONA" then
            local num = tostring(n)
            if (fmt == "MOVIE" and n == 1)
                or only:match("^%a+0*" .. num .. "$")
                or only:match("^%a+0*" .. num .. "[%-]") then
                return only
            end
        end
        return nil
    end
    -- Sin número: solo tiene sentido si la obra tiene un único episodio.
    return single_episode_key(work)
end

local function try_local_resolution(data, raw_path)
    if raw_path:find("://", 1, true) then return nil end
    local abs = abs_local_path(raw_path)
    local dir, fname = utils.split_path(abs)
    if not fname or fname == "" then return nil end
    local n = parse_episode_number(fname)

    local seen = {}
    local work_keys = {}
    local function consider_folder(part)
        local key = normalize_title(part)
        if key == "" then return end
        local wks = data.title_index and data.title_index[key]
        if type(wks) ~= "table" then return end
        for _, wk in ipairs(wks) do
            if not seen[wk] then
                seen[wk] = true
                work_keys[#work_keys + 1] = wk
            end
        end
    end

    if dir then
        for part in dir:gmatch("[^\\/]+") do
            consider_folder(part)
        end
    end
    if #work_keys == 0 then return nil end

    local matches = {}
    for _, wk in ipairs(work_keys) do
        local work = data.works[wk]
        if work then
            local code = nil
            if n then
                code = code_for_number(work, n)
            else
                local fmt = string.upper(tostring(work.format or ""))
                if fmt == "MOVIE" then
                    code = code_for_number(work, 1)
                else
                    code = single_episode_key(work)
                end
            end
            if code then
                matches[#matches + 1] = { work_key = wk, work = work, code = code, source = "local" }
            end
        end
    end
    if #matches == 1 then return matches[1] end
    if #matches > 1 then
        msg.verbose("[subsdb] fallback local ambiguo: " .. tostring(#matches) .. " obras")
    end
    return nil
end

local function select_candidates(work, code)
    local eps = work and work.episodes or nil
    local list = eps and eps[code] or nil
    if type(list) ~= "table" then return {} end
    local lang_rank, ver_rank = {}, {}
    for i, v in ipairs(opt_languages) do lang_rank[v:lower()] = i end
    for i, v in ipairs(opt_versions) do ver_rank[v:lower()] = i end
    local out = {}
    for _, c in ipairs(list) do
        if type(c) == "table" then
            local lr = lang_rank[tostring(c.lang or ""):lower()]
            local vr = ver_rank[tostring(c.version or ""):lower()]
            local official = c.official == true
            local allowed = (official and opts.include_official)
                or ((not official) and opts.include_fansubs)
            if lr and vr and allowed then
                out[#out + 1] = {
                    cand = c,
                    lang_rank = lr,
                    ver_rank = vr,
                }
            end
        end
    end
    table.sort(out, function(a, b)
        if a.lang_rank ~= b.lang_rank then return a.lang_rank < b.lang_rank end
        if a.ver_rank ~= b.ver_rank then return a.ver_rank < b.ver_rank end
        local ga = tostring(a.cand.group or ""):lower()
        local gb = tostring(b.cand.group or ""):lower()
        if ga ~= gb then return ga < gb end
        local ra = tostring(a.cand.release or ""):lower()
        local rb = tostring(b.cand.release or ""):lower()
        if ra ~= rb then return ra < rb end
        return tostring(a.cand.path or "") < tostring(b.cand.path or "")
    end)
    local result = {}
    for i, item in ipairs(out) do result[i] = item.cand end
    return result
end

-- ---------------------------------------------------------------------------
-- Fuentes temporales de sesión
-- ---------------------------------------------------------------------------

local is_win_cmd = is_win
local fs_mkdir_args = is_win_cmd and { "cmd.exe", "/d", "/c", "mkdir" }
    or { "mkdir", "-p", "--" }
local fs_rmdir_args = is_win_cmd and { "cmd.exe", "/d", "/c", "rmdir", "/s", "/q" }
    or { "rm", "-rf", "--" }

local function fs_command(base, path)
    local args = {}
    for i = 1, #base do args[i] = base[i] end
    args[#args + 1] = path
    for _ = 1, 3 do
        local r = utils.subprocess({ args = args, playback_only = false })
        if r and r.status ~= -1 then return r end
    end
    return nil
end

local function fs_mkdir(path)
    return fs_command(fs_mkdir_args, path)
end

local function fs_rmtree(path)
    return fs_command(fs_rmdir_args, path)
end

local function copy_file(src, dst)
    if not src or not dst then return false end
    local info = utils.file_info(dst)
    if info and not info.is_dir then return true end
    local fi = io.open(src, "rb")
    if not fi then return false end
    local fo = io.open(dst, "wb")
    if not fo then fi:close(); return false end
    local ok = true
    while true do
        local chunk = fi:read(65536)
        if not chunk then break end
        local wok, werr = fo:write(chunk)
        if not wok then ok = false; break end
    end
    fi:close()
    fo:close()
    if not ok then
        pcall(os.remove, dst)
    end
    return ok
end

local temp_root_cache = nil
local session_id = nil
local session_counter = 0
local session_dir = nil
local last_session_dir = nil
local session_fonts_dir = nil
local font_dir_state = nil
local remove_subsdb_tracks -- forward declaration (defined below)
local start_session_watcher -- forward declaration (defined below)
local session_watchers = {} -- pid -> watcher desacoplado ya iniciado

local function get_temp_root()
    if temp_root_cache then return temp_root_cache end
    local temp = os.getenv("TMP") or os.getenv("TEMP")
    if not temp or temp == "" then return nil end
    temp_root_cache = utils.join_path(temp, "subsdb-mpv")
    return temp_root_cache
end

local function get_session_id()
    if session_id then return session_id end
    local pid = mp.get_property_number("pid") or 0
    math.randomseed(os.time() + pid)
    session_counter = session_counter + 1
    local suffix = math.random(1000, 9999) + (session_counter - 1) * 10000
    session_id = string.format("%d_%d_%d", os.time(), pid, suffix)
    return session_id
end

local function get_session_fonts_dir()
    if session_fonts_dir then
        local early_root = get_temp_root()
        if early_root and type(start_session_watcher) == "function" then
            start_session_watcher(early_root)
        end
        return session_fonts_dir
    end
    local root = get_temp_root()
    if not root then return nil end
    local sid = get_session_id()
    session_dir = utils.join_path(root, sid)
    last_session_dir = session_dir
    session_fonts_dir = utils.join_path(session_dir, "fonts")
    local info = utils.file_info(session_fonts_dir)
    if not (info and info.is_dir) then
        local mk = is_win and session_fonts_dir:gsub("/", "\\") or session_fonts_dir
        fs_mkdir(mk)
        info = utils.file_info(session_fonts_dir)
        if not (info and info.is_dir) then
            msg.warn("[subsdb] no se pudo crear carpeta de fuentes: " .. tostring(session_fonts_dir))
            session_fonts_dir = nil
            return nil
        end
    end
    if type(start_session_watcher) == "function" then
        start_session_watcher(root)
    end
    return session_fonts_dir
end

local function prepare_fonts(data, candidates)
    local needed = {}
    local seen = {}
    local list = type(data.fonts) == "table" and data.fonts or {}
    for _, c in ipairs(candidates) do
        local fids = c.fonts
        if type(fids) == "table" then
            for _, fid in ipairs(fids) do
                local idx = tonumber(fid)
                local rel = idx and list[idx + 1] or nil
                if type(rel) == "string" and rel ~= "" and not seen[rel] then
                    seen[rel] = true
                    needed[#needed + 1] = rel
                end
            end
        end
    end
    if #needed == 0 then return false end

    local dst_dir = get_session_fonts_dir()
    if not dst_dir then return false end

    if not font_dir_state then
        local old = mp.get_property("sub-fonts-dir") or ""
        font_dir_state = { old = old, applied = false }
    end

    local root = data.library_root
    for _, rel in ipairs(needed) do
        local src = utils.join_path(root, rel)
        local base = basename_raw(rel)
        if base and base ~= "" then
            local dst = utils.join_path(dst_dir, base)
            if not copy_file(src, dst) then
                msg.verbose("[subsdb] fuente no copiada: " .. tostring(src))
            end
        end
    end

    if session_fonts_dir then
        local target = is_win and session_fonts_dir:gsub("/", "\\") or session_fonts_dir
        local call_ok, set_ok, set_err = pcall(mp.set_property, "sub-fonts-dir", target)
        if call_ok and set_ok then
            font_dir_state.applied = true
            msg.verbose("[subsdb] sub-fonts-dir = " .. target)
        else
            msg.warn("[subsdb] no se pudo fijar sub-fonts-dir: " .. tostring(set_err))
        end
    end
    return true
end

local function remove_root_if_empty(root)
    if not root then return end
    local rinfo = utils.file_info(root)
    if not (rinfo and rinfo.is_dir) then return end
    local entries = utils.readdir(root, "all") or {}
    local count = 0
    for _, e in ipairs(entries) do
        if e ~= "." and e ~= ".." then count = count + 1 end
    end
    if count == 0 then
        local root_win = is_win and (root:gsub("/", "\\")) or root
        local args = is_win and { "cmd.exe", "/d", "/c", "rmdir", root_win }
            or { "rmdir", root }
        pcall(utils.subprocess, { args = args, playback_only = false })
    end
end

local function ps_quote(s)
    return "'" .. tostring(s):gsub("'", "''") .. "'"
end

local function powershell_exe()
    local sysroot = os.getenv("SystemRoot") or os.getenv("WINDIR")
    if sysroot and sysroot ~= "" then
        local p = sysroot:gsub("[/\\]+$", "")
            .. "\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"
        local info = utils.file_info(p)
        if info and not info.is_dir then return p end
    end
    return "powershell.exe"
end

local function spawn_detached_powershell(script)
    if not is_win then return false end
    local args = {
        powershell_exe(), "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden",
        "-Command", script,
    }
    for _ = 1, 3 do
        local ok, res = pcall(utils.subprocess, {
            args = args,
            detach = true,
            playback_only = false,
        })
        if not ok or type(res) ~= "table" then return false end
        if res.status == 0 then return true end
        if res.status ~= -1 then return false end
    end
    return false
end

-- Windows keeps the session fonts open until mpv/libmpv is fully torn down.
-- Spawn a detached helper that waits for exit and retries the delete; it has
-- no console window and never blocks mpv shutdown.
local function schedule_deferred_cleanup(target, root)
    if not is_win or not target or not root then return false end
    local sess = ps_quote(target:gsub("/", "\\"))
    local rootp = ps_quote(root:gsub("/", "\\"))
    local script = table.concat({
        "$ErrorActionPreference='SilentlyContinue';",
        "$sessPath=" .. sess .. ";",
        "$rootPath=" .. rootp .. ";",
        "Start-Sleep -Milliseconds 1500;",
        "for($i=0;$i -lt 12;$i++){",
        "if(-not (Test-Path -LiteralPath $sessPath)){break};",
        "Remove-Item -LiteralPath $sessPath -Recurse -Force -ErrorAction SilentlyContinue;",
        "if(-not (Test-Path -LiteralPath $sessPath)){break};",
        "Start-Sleep -Milliseconds 500",
        "};",
        "if((Test-Path -LiteralPath $rootPath) -and -not (Get-ChildItem -LiteralPath $rootPath -Force -ErrorAction SilentlyContinue)){",
        "Remove-Item -LiteralPath $rootPath -Force -ErrorAction SilentlyContinue",
        "}",
    }, " ")
    return spawn_detached_powershell(script)
end

-- Un watcher por PID de mpv espera a que muera el proceso y borra todas las
-- sesiones de ese PID aunque termine por crash/kill o sin shutdown.
start_session_watcher = function(root)
    if not is_win or not root then return false end
    local pid = mp.get_property_number("pid")
    if not pid or pid <= 0 then return false end
    local pid_i = math.floor(pid)
    if session_watchers[pid_i] then return true end
    local rootp = ps_quote(root:gsub("/", "\\"))
    local script = table.concat({
        "$ErrorActionPreference='SilentlyContinue';",
        "$rootPath=" .. rootp .. ";",
        "$procId=" .. tostring(pid_i) .. ";",
        "$pattern='^[0-9]+_' + $procId + '_[0-9]+$';",
        "$procStart=0;",
        "$p=Get-Process -Id $procId -ErrorAction SilentlyContinue;",
        "if($p){$procStart=$p.StartTime.ToFileTimeUtc()};",
        "while($true){$p=Get-Process -Id $procId -ErrorAction SilentlyContinue; if(-not $p -or $p.StartTime.ToFileTimeUtc() -ne $procStart){break}; Start-Sleep -Milliseconds 500};",
        "Start-Sleep -Milliseconds 300;",
        "for($i=0;$i -lt 20;$i++){",
        "$dirs=Get-ChildItem -LiteralPath $rootPath -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match $pattern };",
        "if(-not $dirs){break};",
        "$dirs | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue };",
        "Start-Sleep -Milliseconds 500",
        "};",
        "if((Test-Path -LiteralPath $rootPath) -and -not (Get-ChildItem -LiteralPath $rootPath -Force -ErrorAction SilentlyContinue)){",
        "Remove-Item -LiteralPath $rootPath -Force -ErrorAction SilentlyContinue",
        "}",
    }, " ")
    if spawn_detached_powershell(script) then
        session_watchers[pid_i] = true
        msg.verbose("[subsdb] watcher de sesión temporal iniciado (pid " .. tostring(pid_i) .. ")")
        return true
    end
    msg.warn("[subsdb] no se pudo iniciar watcher temporal (pid " .. tostring(pid_i) .. ")")
    return false
end

-- Sesiones que siguen existiendo tras un cleanup (stop/error con mpv aún vivo
-- o helper aún en marcha). Se reintentan en el shutdown para borrarlas al cerrar.
local pending_cleanups = {} -- target -> timestamp del helper, o false si falló

local function cleanup_session()
    local root = get_temp_root()
    local now = mp.get_time()
    local targets = {}
    local seen = {}
    local current = session_dir or last_session_dir
    if current then
        targets[#targets + 1] = current
        seen[current] = true
    end
    for p in pairs(pending_cleanups) do
        if not seen[p] then
            targets[#targets + 1] = p
            seen[p] = true
        end
    end
    -- Soltar pistas/fuentes antes de borrar: en Windows libass puede mantener
    -- abiertos los archivos de fuentes hasta destruir el renderer.
    if type(remove_subsdb_tracks) == "function" then
        pcall(remove_subsdb_tracks)
    end
    if font_dir_state and font_dir_state.applied then
        pcall(mp.set_property, "sub-fonts-dir", font_dir_state.old or "")
        font_dir_state.applied = false
    end
    local remaining = false
    for _, target in ipairs(targets) do
        local inside = root and target
            and norm_fullpath(target):sub(1, #norm_fullpath(root)) == norm_fullpath(root)
        if inside then
            local info = utils.file_info(target)
            if info and info.is_dir then
                local r = is_win and fs_rmtree(target:gsub("/", "\\")) or fs_rmtree(target)
                local after_r = utils.file_info(target)
                if after_r and after_r.is_dir then
                    remaining = true
                    local last = pending_cleanups[target]
                    if type(last) == "number" and now - last < 5 then
                        msg.verbose("[subsdb] limpieza diferida en curso: " .. tostring(target))
                    elseif schedule_deferred_cleanup(target, root) then
                        pending_cleanups[target] = now
                        msg.verbose("[subsdb] limpieza diferida programada: " .. tostring(target))
                    else
                        pending_cleanups[target] = false
                        msg.warn("[subsdb] no se pudo programar la limpieza temporal: " .. tostring(target))
                    end
                else
                    pending_cleanups[target] = nil
                    if r and r.status and r.status ~= 0 then
                        -- The directory vanished anyway (another cleanup raced us).
                        msg.verbose("[subsdb] carpeta temporal ya eliminada: " .. tostring(target))
                    end
                end
            else
                pending_cleanups[target] = nil
            end
        else
            pending_cleanups[target] = nil
        end
    end
    if root then remove_root_if_empty(root) end
    -- En éxito o en fallo, invalida el estado de la sesión: si rmdir falló a
    -- medias no se debe reutilizar una carpeta de fuentes parcialmente vacía.
    session_dir = nil
    last_session_dir = nil
    session_fonts_dir = nil
    font_dir_state = nil
    if remaining then session_id = nil end
    return not remaining
end

local function live_mpv_pids()
    if not is_win then return nil end
    local r = utils.subprocess({
        args = { "tasklist", "/NH", "/FO", "CSV" },
        capture_stdout = true,
        capture_stderr = true,
        playback_only = false,
    })
    if not r or r.status ~= 0 or type(r.stdout) ~= "string" then return nil end
    local pids = {}
    for line in r.stdout:gmatch("[^\r\n]+") do
        local name, pid = line:match('^"([^"]*)","(%d+)"')
        if name and pid and name:lower():sub(1, 3) == "mpv" then
            pids[tonumber(pid)] = true
        end
    end
    return pids
end

local function cleanup_stale_sessions()
    local root = get_temp_root()
    if not root then return end
    local rinfo = utils.file_info(root)
    if not (rinfo and rinfo.is_dir) then return end
    local pids = live_mpv_pids()
    if not pids then return end
    local current_pid = mp.get_property_number("pid") or 0
    local entries = utils.readdir(root, "all") or {}
    for _, name in ipairs(entries) do
        if name ~= "." and name ~= ".." then
            local pid_s = name:match("^%d+_(%d+)_%d+$")
            local pid = pid_s and tonumber(pid_s) or nil
            if pid and pid ~= current_pid and not pids[pid] then
                local p = utils.join_path(root, name)
                local info = utils.file_info(p)
                if info and info.is_dir then
                    local r = is_win and fs_rmtree(p:gsub("/", "\\")) or fs_rmtree(p)
                    if r and r.status == 0 then
                        msg.info("[subsdb] sesión temporal huérfana eliminada: " .. name)
                    else
                        msg.warn("[subsdb] no se pudo limpiar sesión huérfana: " .. name)
                    end
                end
            end
        end
    end
    remove_root_if_empty(root)
end

-- ---------------------------------------------------------------------------
-- Carga de pistas y selección nativa de mpv
-- ---------------------------------------------------------------------------

local playback = {
    gen = 0,
    path = nil,
    is_url = false,
    attempts = 0,
    max_attempts = 0,
    timer = nil,
    added = {},
}

local function cancel_timer()
    if playback.timer then
        if playback.timer.kill then playback.timer:kill() end
        playback.timer = nil
    end
end

remove_subsdb_tracks = function()
    local tracks = mp.get_property_native("track-list") or {}
    for _, tr in ipairs(tracks) do
        if tr.type == "sub" and tr.external and type(tr.title) == "string"
            and tr.title:sub(1, #SUBSDB_MARKER) == SUBSDB_MARKER then
            pcall(mp.commandv, "sub-remove", tostring(tr.id))
        end
    end
end

local function track_label(c)
    local group = tostring(c.group or "")
    local version = tostring(c.version or "")
    local release = tostring(c.release or "")
    local lang = tostring(c.lang or "")
    local parts = {}
    if version ~= "" then parts[#parts + 1] = version end
    if group ~= "" then parts[#parts + 1] = group end
    if release ~= "" then parts[#parts + 1] = release end
    if lang ~= "" then parts[#parts + 1] = lang end
    return table.concat(parts, " · ")
end

local function find_track_id_by_path(path)
    local np = norm_fullpath(path)
    for _, tr in ipairs(mp.get_property_native("track-list") or {}) do
        if tr.type == "sub" and tr.external and tr["external-filename"]
            and norm_fullpath(tr["external-filename"]) == np then
            return tr.id
        end
    end
    return nil
end

-- Réplica mínima de mp_match_lang() de mpv (misc/language.c) para ordenar
-- pistas según options/slang de mpv.conf. Solo se usa para decidir si una
-- pista de SubsDB debe ganar a la pista ya seleccionada por mpv; nunca
-- sustituye el orden de slang ni usa languages de subsdb.conf como prioridad.
local LANG_CANON = {
    es = "spa", spa = "spa",
    en = "eng", eng = "eng",
    pt = "por", por = "por",
    fr = "fre", fre = "fre", fra = "fre",
    de = "ger", ger = "ger", deu = "ger",
    it = "ita", ita = "ita",
    ru = "rus", rus = "rus",
    ja = "jpn", jpn = "jpn",
    ko = "kor", kor = "kor",
    zh = "chi", chi = "chi", zho = "chi",
    ca = "cat", cat = "cat",
    gl = "glg", glg = "glg",
    eu = "baq", baq = "baq", eus = "baq",
    ar = "ara", ara = "ara",
    nl = "dut", dut = "dut", nld = "dut",
    pl = "pol", pol = "pol",
    tr = "tur", tur = "tur",
    sv = "swe", swe = "swe",
    no = "nor", nor = "nor", nb = "nob", nob = "nob", nn = "nno", nno = "nno",
    da = "dan", dan = "dan",
    fi = "fin", fin = "fin",
    cs = "cze", cze = "cze", ces = "cze",
    hu = "hun", hun = "hun",
    ro = "rum", rum = "rum", ron = "rum",
    el = "gre", gre = "gre", ell = "gre",
    he = "heb", heb = "heb",
    uk = "ukr", ukr = "ukr",
    vi = "vie", vie = "vie",
    th = "tha", tha = "tha",
    id = "ind", ind = "ind",
    ms = "may", may = "may", msa = "may",
    hi = "hin", hin = "hin",
    bg = "bul", bul = "bul",
    hr = "hrv", hrv = "hrv",
    sr = "srp", srp = "srp",
    bs = "bos", bos = "bos",
    sk = "slo", slo = "slo", slk = "slo",
    sl = "slv", slv = "slv",
    lt = "lit", lit = "lit",
    lv = "lav", lav = "lav",
    et = "est", est = "est",
    is = "ice", ice = "ice", isl = "ice",
    mk = "mac", mac = "mac", mkd = "mac",
    sq = "alb", alb = "alb", sqi = "alb",
    be = "bel", bel = "bel",
    ka = "geo", geo = "geo", kat = "geo",
    hy = "arm", arm = "arm", hye = "arm",
    az = "aze", aze = "aze",
    kk = "kaz", kaz = "kaz",
    uz = "uzb", uzb = "uzb",
    fa = "per", per = "per", fas = "per",
    ur = "urd", urd = "urd",
    bn = "ben", ben = "ben",
    ta = "tam", tam = "tam",
    te = "tel", tel = "tel",
    ml = "mal", mal = "mal",
    kn = "kan", kan = "kan",
    mr = "mar", mar = "mar",
    gu = "guj", guj = "guj",
    pa = "pan", pan = "pan",
    af = "afr", afr = "afr",
    sw = "swa", swa = "swa",
    und = "und",
}

local function split_lang_parts(s)
    local out = {}
    local v = tostring(s or "")
    for part in v:gmatch("[^-]+") do
        if part ~= "" then out[#out + 1] = part end
    end
    return out
end

local function canon_lang(code)
    local c = tostring(code or ""):lower()
    return LANG_CANON[c] or c
end

local function mp_match_lang_score(slang_parts, lang)
    if not lang or lang == "" or #slang_parts == 0 then return 0 end
    local parts = split_lang_parts(lang)
    local n = #parts
    if n == 0 then return 0 end
    local best = 0
    for idx = 1, #slang_parts do
        local sparts = slang_parts[idx]
        local part = 0
        local score = 0
        for j = 1, #sparts do
            local s = sparts[j]
            if part == 0 then
                if canon_lang(parts[1]) ~= canon_lang(s) then break end
                score = 2147483647 - (idx - 1)
                part = 1
            else
                if part >= n then break end
                if parts[part + 1]:lower() ~= s:lower() then
                    score = score - 1000
                end
                part = part + 1
            end
        end
        score = score - (n - part) * 1000
        if score > best then best = score end
    end
    return best
end

local function slang_parts_from_opts()
    local raw = mp.get_property_native("options/slang")
    local list = {}
    if type(raw) == "table" then
        for _, v in ipairs(raw) do
            local s = tostring(v or "")
            if s ~= "" then list[#list + 1] = split_lang_parts(s) end
        end
    elseif type(raw) == "string" then
        for s in raw:gmatch("[^,]+") do
            s = s:gsub("^%s+", ""):gsub("%s+$", "")
            if s ~= "" then list[#list + 1] = split_lang_parts(s) end
        end
    end
    return list
end

local function apply_slang_selection()
    local sid_opt = tostring(mp.get_property("options/sid") or "auto")
    if sid_opt ~= "auto" and sid_opt ~= "" then
        return tonumber(mp.get_property("sid"))
    end
    local slang = slang_parts_from_opts()
    local cur_sid = tonumber(mp.get_property("sid"))
    local cur_score = 0
    local best_id, best_score = nil, 0
    for _, tr in ipairs(mp.get_property_native("track-list") or {}) do
        if tr.type == "sub" then
            local sc = mp_match_lang_score(slang, tr.lang)
            if cur_sid and tr.id == cur_sid then cur_score = sc end
            if tr.external and type(tr.title) == "string"
                and tr.title:sub(1, #SUBSDB_MARKER) == SUBSDB_MARKER then
                if sc > best_score then
                    best_score = sc
                    best_id = tr.id
                end
            end
        end
    end
    if best_id and best_score > cur_score then
        local ok, err = pcall(mp.set_property, "sid", best_id)
        if ok then
            msg.verbose("[subsdb] sid=" .. tostring(best_id) .. " por slang (score " .. tostring(best_score) .. " > " .. tostring(cur_score) .. ")")
            return best_id
        end
        msg.verbose("[subsdb] no se pudo fijar sid: " .. tostring(err))
    end
    return cur_sid
end

local function add_tracks(resolved, data, candidates)
    local work = resolved.work
    local code = resolved.code
    local root = data.library_root
    remove_subsdb_tracks()
    prepare_fonts(data, candidates)

    local added = {}
    local labels = {}
    local loaded_langs = {}
    for _, c in ipairs(candidates) do
        local rel = tostring(c.path or "")
        if rel ~= "" then
            local abs = utils.join_path(root, rel)
            local fi = utils.file_info(abs)
            if fi and not fi.is_dir then
                local marker = SUBSDB_MARKER
                local detail_parts = {}
                if tostring(c.version or "") ~= "" then detail_parts[#detail_parts + 1] = tostring(c.version) end
                if tostring(c.group or "") ~= "" then detail_parts[#detail_parts + 1] = tostring(c.group) end
                if tostring(c.release or "") ~= "" then detail_parts[#detail_parts + 1] = tostring(c.release) end
                local title = marker .. table.concat(detail_parts, " · ")
                local lang = tostring(c.lang or "")
                mp.commandv("sub-add", abs, "auto", title, lang)
                local id = find_track_id_by_path(abs)
                if id then added[id] = c end
                labels[#labels + 1] = track_label(c)
                loaded_langs[#loaded_langs + 1] = lang
            else
                msg.verbose("[subsdb] subtítulo ausente: " .. tostring(abs))
            end
        end
    end
    playback.added = added

    apply_slang_selection()

    local lang_order = {}
    local lang_counts = {}
    for _, l in ipairs(loaded_langs) do
        if l ~= "" then
            if not lang_counts[l] then
                lang_counts[l] = 0
                lang_order[#lang_order + 1] = l
            end
            lang_counts[l] = lang_counts[l] + 1
        end
    end
    local spec_parts = {}
    local plain_parts = {}
    for _, l in ipairs(lang_order) do
        spec_parts[#spec_parts + 1] = l .. "=" .. tostring(lang_counts[l])
        plain_parts[#plain_parts + 1] = l .. " (" .. tostring(lang_counts[l]) .. ")"
    end
    local badges_spec = table.concat(spec_parts, ";")
    local badges_text = table.concat(plain_parts, "  ")
    local gen = playback.gen
    local title_str = tostring(work.title or resolved.work_key or "?")
    local ep_str = tostring(code or "?")
    local loaded_text = tr("loaded", title_str, ep_str, #labels)
    mp.add_timeout(0.08, function()
        if gen ~= playback.gen then return end
        ui_toast(loaded_text, "info", 6500, badges_spec, badges_text)
        msg.info("[subsdb] " .. loaded_text .. " | " .. table.concat(labels, " | "))
    end)
end

local function apply_resolved(gen, data, resolved)
    if gen ~= playback.gen then return end
    cancel_timer()
    local work = resolved.work
    local code = resolved.code
    local candidates = select_candidates(work, code)
    if #candidates == 0 then
        local title = tostring(work.title or resolved.work_key or "?")
        ui_toast(tr("no_candidates", title, tostring(code)), "warn", 5000)
        msg.info("[subsdb] sin candidatas tras filtrar para " .. title .. " " .. tostring(code))
        return
    end
    msg.info(string.format(
        "[subsdb] resuelto %s %s (%s) -> %d pista(s)",
        tostring(work.title or resolved.work_key), tostring(code), tostring(resolved.source or "?"),
        #candidates
    ))
    add_tracks(resolved, data, candidates)
end

local function try_resolve(gen)
    if gen ~= playback.gen or not opts.enabled then return end
    local data, ierr = load_index()
    if not data then
        if playback.attempts == 0 then
            ui_toast("SubsDB · " .. tostring(ierr or tr("index_unavailable")), "warn", 5000)
            msg.warn("[subsdb] " .. tostring(ierr))
        end
        return
    end

    local path = playback.path or ""
    local ctx = read_context()
    if ctx and context_matches(ctx, path, playback.is_url) then
        local mid = tonumber(ctx.mediaId)
        if mid and mid > 0 then
            local wk = "anilist:" .. tostring(mid)
            local work = data.works[wk]
            if not work then
                ui_toast(
                    tr("not_in_library", tostring(ctx.mediaTitle or ("AniList " .. tostring(mid)))),
                    "warn", 5000
                )
                msg.info("[subsdb] mediaId " .. tostring(mid) .. " no está en el índice")
                return
            end
            local n = tonumber(ctx.episodeNumber)
            if not n then n = parse_episode_number(ctx.aniDbEpisode or "") end
            local code = code_for_number(work, n)
            if code then
                apply_resolved(gen, data, { work_key = wk, work = work, code = code, source = "seanime" })
                return
            end
            ui_toast(
                tr("episode_unmapped", tostring(work.title or wk), tostring(ctx.episodeNumber or "?")),
                "warn", 5000
            )
            msg.info("[subsdb] episodio no mapeado para " .. tostring(wk))
            return
        end
    end

    if not playback.is_url then
        local local_res = try_local_resolution(data, path)
        if local_res then
            apply_resolved(gen, data, local_res)
            return
        end
    end

    if playback.attempts < playback.max_attempts then
        playback.attempts = playback.attempts + 1
        cancel_timer()
        playback.timer = mp.add_timeout(1.0, function()
            playback.timer = nil
            try_resolve(gen)
        end)
        return
    end

    local base = basename_raw(path)
    if base == "" then base = current_lang == "en" and "current file" or "archivo actual" end
    ui_toast(tr("no_match", base), "warn", 5000)
    msg.info("[subsdb] sin coincidencia para " .. base)
end

local function start_file(path)
    playback.gen = playback.gen + 1
    cancel_timer()
    remove_subsdb_tracks()
    playback.path = path or ""
    playback.is_url = tostring(playback.path):find("://", 1, true) ~= nil
    playback.attempts = 0
    playback.max_attempts = playback.is_url and 10 or 4
    playback.added = {}
    if not opts.enabled then
        msg.verbose("[subsdb] desactivado")
        return
    end
    if playback.path == "" then return end
    try_resolve(playback.gen)
end

-- ---------------------------------------------------------------------------
-- Eventos / mensajes
-- ---------------------------------------------------------------------------

read_opts()
pcall(cleanup_stale_sessions)

mp.register_event("file-loaded", function()
    local path = mp.get_property("path") or ""
    start_file(path)
end)

mp.register_event("end-file", function(ev)
    playback.gen = playback.gen + 1
    cancel_timer()
    playback.added = {}
    local reason = ev and ev.reason or nil
    if reason == "quit" or reason == "stop" or reason == "error" then
        pcall(cleanup_session)
    end
end)

mp.register_event("shutdown", function()
    cancel_timer()
    pcall(cleanup_session)
end)

mp.register_script_message("reload", function()
    read_opts()
    index_cache = nil
    local path = mp.get_property("path") or ""
    if path ~= "" then start_file(path) end
end)
