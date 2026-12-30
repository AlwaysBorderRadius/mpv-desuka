<div align="center">

🇬🇧 English | [🇪🇸 Español](README.es.md)

[![Downloads](https://img.shields.io/github/downloads/AlwaysBorderRadius/mpv-desuka/total?style=for-the-badge)](https://github.com/AlwaysBorderRadius/mpv-desuka/releases) [![Release](https://img.shields.io/github/v/release/AlwaysBorderRadius/mpv-desuka?style=for-the-badge)](https://github.com/AlwaysBorderRadius/mpv-desuka/releases) [![Stars](https://img.shields.io/github/stars/AlwaysBorderRadius/mpv-desuka?style=for-the-badge)](https://github.com/AlwaysBorderRadius/mpv-desuka/stargazers)

# ✨MPV DESUKA✨

</div>

**mpv Desuka** is a custom mpv distribution based on AnimeJaNai, bundling several projects into a single, more accessible package. Made to watch anime in the best possible quality and convenience.

These projects range from shaders that upscale the image in real time, enhance sharpness and reduce artifacts, to extra tools that automatically organize screenshots, edit subtitles without leaving the player, plus DiscordRPC integration.

All of this with a complete, modern interface that's more accessible than stock mpv or mpvnet. You can even customize the player's design and behavior to your liking.

> 📝 *Best paired with [Seanime](https://github.com/5rahim/seanime) for torrent streaming and local library playback*

> 📝 *Also suitable for movies and live-action series, but don't use the shaders there, uh.*

<img width="2674" height="1383" alt="Screenshot" src="https://github.com/user-attachments/assets/5cd75896-288f-4925-b76c-2bd874ac11f9" />

## 📦 Downloads

|          | Full portable (Windows / Linux (wine/proton)) | Patch (on AnimeJaNai v3.12.6) |
| ---------- | ----------------------------------------------- | --------------------------- |
| File  | [mpv-desuka-v2.0-ajn-v3.12.6-full.7z](https://github.com/AlwaysBorderRadius/mpv-desuka/releases/download/v2.0/mpv-desuka-v2.0-ajn-v3.12.6-full.7z)                                              | [mpv-desuka-v2.0-ajn-v3.12.6-patch.zip](https://github.com/AlwaysBorderRadius/mpv-desuka/releases/download/v2.0/mpv-desuka-v2.0-ajn-v3.12.6-patch.zip)                          |
| Requires | nothing (base included)                          | [AJN v3.12.6](https://github.com/the-database/mpv-upscale-2x_animejanai/releases/tag/3.12.6)                          |

> 📝 Modifications made exclusively for [AnimeJaNai v3.12.6](https://github.com/the-database/mpv-upscale-2x_animejanai/releases/tag/3.12.6). Don't use on another version; if AnimeJaNai updates, wait for the mpv Desuka update.

## 🧰 Installation

You can install mpv Desuka in two ways:

1. **Full portable version:** download and extract the `Full portable` file wherever you want.
2. **Patch version:** download and install [AnimeJaNai v3.12.6](https://github.com/the-database/mpv-upscale-2x_animejanai/releases/tag/3.12.6) in your favorite format (installer or portable) and for your operating system (Windows or Linux). Then extract the mpv Desuka `Patch` contents over the AnimeJaNai installation and overwrite the files.

Once installed:

- Open `mpv desuka\AnimeJaNaiManager.exe` and go to the **Components** tab.
  - If you have an RTX 30/40/50 GPU, as soon as you open the app or go to the tab, a popup will ask you to install some dependencies. Install everything it recommends.
  - If you have a different GPU, it may not ask for anything, but I still recommend opening the manager the first time before using mpv Desuka, just in case.
- After that, close it and you can launch mpv. Enjoy mpv Desuka! :D

### Additional basic configuration

Some changes you might be interested in making.

<details><summary> ➡️ Click to expand ⬅️ </summary>

- Saving the current **volume level** between sessions is disabled by default.  
  → To enable it, open `mpv desuka\portable_config\mpvnet.conf` and change `remember-volume=no` to `yes`.

- The **"watch later"** feature is also disabled by default.  
  → To enable it, open `mpv desuka\portable_config\mpv.conf`, change `resume-playback=no` to `yes` and uncomment `watch-later-options=start`.

- Audio and subtitle tracks will load automatically in this order, regardless of their position (you can change it in `mpv desuka\portable_config\mpv.conf`):  
  → **Audio:** `Japanese`, `English`, `Spanish`, etc.  
  → **Subtitles:** `Spanish`, `Latin American`, `English`, etc.

- The interface is in Spanish by default.  
  → If you want to switch it to English, open `mpv desuka\portable_config\script-opts\modernx.conf` and change `language=es` to `en`.

> 📝 I also recommend checking the collapsibles in the 🧩 What's included? section to learn more about the advanced features of the different mpv Desuka pieces and customize them to your liking.

---

</details>

## 🧩 What's included?

### [AnimeJaNai](https://github.com/the-database/mpv-upscale-2x_animejanai) · Base

> **Version:** v3.12.6  

Modified version of the mpv/mpvnet players by AnimeJaNai.

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Some important details

- AnimeJaNai includes its own updater, but it's disabled by default, as it would overwrite some of our changes, and if the app structure changes again in the future, everything would break. I keep a config file so advanced users who want to tinker can do so.

  - At: `mpv desuka\portable_config\script-opts\animejanai_update.conf`

---

</details>

### [AnimeJaNai V2, V3.1 & SD V1](https://github.com/the-database/mpv-upscale-2x_animejanai) · ONNX Shader

> **Source:** V2 included from [2x_AnimeJaNai_V2_ModelsOnly.zip](https://github.com/the-database/mpv-upscale-2x_animejanai/releases/download/2.0.0/2x_AnimeJaNai_V2_ModelsOnly.zip) (AJN v2.0.0). AJN no longer distributes them and we keep them here.  
> **Version:** V2, V3.1 and SD V1  

Neural-network shaders. These are models specifically trained to upscale anime to 4K in real time, while you watch. The highest-quality option: they clean artifacts, recover detail and refine line art, at the cost of needing more GPU power.

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Some important details

**V2:** Remasters the image to 4K, drastically increasing sharpness and detail while removing artifacts, but in some cases it can look odd in scenes with blur or chromatic aberration.  

**V3.1:** Recommended for purists. Remasters the image to 4K keeping every detail, fixing line art, removing jagged edges and other artifacts it may have, while preserving the original blur effects and chromatic aberration. Although the difference is hard to appreciate in the Standard variant, luckily it includes a Sharp variant (enabled by default) that offers the same with a bit more sharpness.  

**SD V1:** Same as V2, but designed for retro anime (old, sub-1080p). Includes an optional extra component called "Temporal Fix", which cleans artifacts typical of old anime so they don't contaminate the upscale.

https://github.com/user-attachments/assets/13f05267-cd61-4de9-ad7f-ce8030102465

  - I've configured the SD V1 model into 3 profiles (Retro SD V1 Quality/Balanced/Performance):
    - **Retro SD V1 Quality:**  applies Temporal Fix on the upscaled frame.
    - **Retro SD V1 Balanced:**  applies it before upscaling, at original resolution.
    - **Retro SD V1 Performance:**  doesn't use it.

- The V3 model variants live together in the default profiles ("Default Profiles"). If you want to use the Standard variant, open the AnimeJaNai Manager and in its profiles, change the **Model Preset** button from `Sharp` to `Standard`.

---

</details>

### [**Anime4K**](https://github.com/bloc97/Anime4K) · GLSL Shader

> **Version:** v4.0.1  

Lightweight shaders combining classic filters with small neural networks. They clean artifacts and upscale the image in real time, without needing powerful hardware. In return, they tend to smooth the image and may lose background and texture detail.

### **ModernX** · Script

> **Source:** [Fork](https://github.com/zydezu/ModernX) most maintained as the base today  
> **Version:** ([739a201](https://github.com/zydezu/ModernX/commit/739a201b15547cccf39cd37cd2e6b32d0ab623e3) · Jul 25, 2026) + Desuka modifications  

Modern interface for mpv, with LOTS of custom modifications.

[ModernX Demo.webm](https://github.com/user-attachments/assets/62ef7985-2fb5-4f2a-93ca-3e86ef8f28c4)

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Differences from the base version

- **Menus**

  - Added button in the top-left corner that opens an advanced menu with every function and option of the player

  - The advanced menu also includes mpv Desuka's own actions, like:
    - Access to Anime4K modes.
    - Enable/Disable Discord Rich Presence for the session.
    - Check for mpv Desuka updates.
    - Direct link to the releases page.

  - Now the subs/audio/video buttons drop down a menu where you can directly pick the track you want.

  - When tracks have neither name nor language associated, it shows e.g.: Audio track 1, Video track 1...

  - New menu to pick shaders (AnimeJaNai and Anime4K). With empty AnimeJaNai profiles hidden until you rename them when you modify them.

  - Menus support submenus, scrolling support and closing by clicking outside of them.

  - And their appearance is customizable too.

- **New buttons**

  - Video track selector (useful if a single file has SDR/HDR versions) with tooltip.
  - Shader selector, with a tooltip showing the shader or shader combination in use.
  - Shortcut to the new `quick_subtitle_edit.lua` to edit subtitles from the player (yes, no joke, more details below).

- I've added tooltips to the audio button too.

- I've readjusted the height between the buttons and the progress bar, so tooltips fit and don't overlap the time or the chapters.

- Now tooltips stay fixed, pinned to the button, instead of moving with the mouse (better accessibility and optimization).

- **Modern, unified notifications**

  - A single notification system for the whole interface. "Messages" from commands, buttons and scripts now use the same channel, preventing texts from piling on top of each other. Now almost everything uses a modern notification card instead of printing text on screen.

  - Each notification uses a color according to its category (info, success, warning, error).

  <img width="3132" height="370" alt="image" src="https://github.com/user-attachments/assets/69f33d45-6941-4aef-9c2e-f58e2dfac4fa" />

  - The notification style is fully customizable.

  <img width="3132" height="228" alt="image" src="https://github.com/user-attachments/assets/7f2809ea-48f7-4272-92a6-c27a89482a23" />

- **Animations for everything, like in modern apps!**

  - Buttons no longer resize nor show their glow effect instantly: now they use quick, smooth transitions.

  - Window buttons now have a new colored glow background on mouse hover (visual preference and better accessibility).

  - Menus have a fade-in and fade-out animation, matching their position.

  - Notifications also have a fade-in and fade-out animation, without repeating when notifications are already on screen.

  - And you can edit the animations' behavior.

- The interface is now also visible when idle, with no video playing, like in any other player. Before, with the interface hidden, you couldn't close the window and could only do it from the taskbar.

- Updated the base script, which includes again:
  - Various minor bugfixes.
  - New progress bar style (YouTube-style chapters).

- New dynamic volume bar with contextual icons and customizable position.

- New dynamic progress bar with contextual icons and customizable position.

- Option to hide the filename extension, enabled by default.

- Interface fully translated to Spanish.

- **Language flags** in tooltips, menus and notifications!
  - 72 languages covered, including Spanish regional ones and some from other countries.
  - Now you can choose how to identify track languages.
    - **Flags:**  `[es]` → 🇪🇸, `[en]` → 🇬🇧, `[es-419]` → 🇲🇽.
    - **Language name:**  Spanish, English, Latin American Spanish, etc. (only available in Spanish and English).
    - **Code:**  `[es]`, `[en]`, `[es-419]`, etc.

- **Customization!** Customize the interface to your liking by editing everything mentioned above in `mpv desuka\portable_config\script-opts\modernx.conf`

- Bug fixes and optimizations:
  - Optimized how the interface lifetime is calculated. Before, when paused, it could freeze mid fade-out, which could occasionally freeze the whole app.

  - Fixed the bug where the interface stayed visible when paused instead of fading out as it should.

  - On-demand thumbnail generation, which could otherwise contribute to overloading the interface with useless requests.

#### ⚙️ Some important details

- Some interface buttons have **two functions**:  
  → **Left Click** = main action  
  → **Right Click** = alternate action

---

</details>

### [**Thumbfast**](https://github.com/po5/thumbfast) · Script

> **Version:** ([0f711de](https://github.com/po5/thumbfast/commit/0f711de3138c9bd6718209d819ac54022c23ded2) · Jun 28, 2026) + Desuka modifications  

Shows thumbnails on the progress bar, like YouTube.  
In my version I fixed the infamous "ERROR! cannot create mpv subprocess" error, this time for real.

### **Custom Screenshots Folder** · Script

> **Source:** Own mix of [customscreenshot.lua](https://github.com/jonniek/mpv-scripts/blob/master/customscreenshot.lua) and [screenshotfolder.lua](https://github.com/zydezu/mpvconfig/blob/main/scripts/screenshotfolder.lua)  
> **Version:** last ([bc8bfe2](https://github.com/jonniek/mpv-scripts/commit/bc8bfe265cc45e51152acf885f7715339843dca7) · Apr 6, 2019) + ([f9b38cf](https://github.com/zydezu/mpvconfig/commit/f9b38cf6b55755ee27ff9f879cd44bb36798e65c) · Jul 10, 2026) + Desuka modifications  

Automatically organizes the screenshots you take by series and season, as you choose.

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Some important details

- Screenshots organized by series and season, according to the chosen mode.
  - By series: `<Screenshot folder> / <Series> / <Series> (N).png`

    - E.g.: `mpv screenshots / Jujutsu Kaisen / Jujutsu Kaisen (1).png`

  - By season: `<Screenshot folder> / <Series> / <Series> <Season> / <Series> <Season> (N).png`

    - E.g.: `mpv screenshots / Jujutsu Kaisen / Jujutsu Kaisen: Shimetsu Kaiyuu - Zenpen / Jujutsu Kaisen: Shimetsu Kaiyuu - Zenpen (1).png`

  - The script comes preconfigured to work directly with my library structure, organized with my other project [AniListRenamer-for-Shoko](https://github.com/AlwaysBorderRadius/AniListRenamer-for-Shoko):

    ```
    📁 Jujutsu Kaisen\
    ├──📁 Jujutsu Kaisen\
    │   ├──🎞️ Jujutsu Kaisen - 01 - Ryomen Sukuna.mkv
    │   └──🎞️ Jujutsu Kaisen - 02 - Por mí.mkv
    ├──📁 Jujutsu Kaisen 2nd Season\
    │   ├──🎞️ Jujutsu Kaisen 2nd Season - 01 - El tesoro escondido (1).mkv
    │   └──🎞️ Jujutsu Kaisen 2nd Season - 02 - El tesoro escondido (2).mkv
    └──📁 Jujutsu Kaisen: Shimetsu Kaiyuu - Zenpen\
        ├──🎞️ Jujutsu Kaisen: Shimetsu Kaiyuu - Zenpen - 01 - Ejecución.mkv
        └──🎞️ Jujutsu Kaisen: Shimetsu Kaiyuu - Zenpen - 02 - Otra vez.mkv
    ```

    It reads the series folder name to identify the series, and the season folder to identify the season.

  - It also includes compatibility with generic names, typical of downloaded anime, like:

    - `[sam] Vinland Saga [BD 1080p FLAC]\[sam] Vinland Saga - 01 [BD 1080p FLAC] [B78ACE46].mkv`
    - `[Foxtrot] Vinland Saga S2 [BD 1080p]\[Foxtrot] Vinland Saga - S02E01 [BD 1080p].mkv`

    But these rules come disabled by default. To enable them:

    - Open `mpv desuka\portable_config\scripts\custom_screenshot_folder.lua`
    - Look for the `custom_rules` table on line 168.
    - Each block is a rule, and above each one there's a comment with an example showing which case it's for. Each block has an `enabled` key to turn the rule on or off (the first matching active rule wins).

  - And if none of them is useful in your case, feed the script to your AI and ask it to make you a new rule.

- If no rule can identify the series, or the video has no containing folder, the screenshot goes to a generic folder called `_unmatched`, where all unclassified screenshots go (`mpv screenshots / _unmatched / <Filename> (N).ext`).
  - You can change the folder name in `mpv desuka\portable_config\script-opts\custom_screenshot_folder.conf` by changing the value of `quarantine_name=_unmatched`.

- With Ctrl+S and the interface button, you take a screenshot of the video without subtitles at native resolution, and with S you capture the whole window including visible subtitles and interface, like a screenshot.

- Notifications in Spanish and English.

- Screenshots go to `mpv screenshots` inside your Pictures folder by default.

- Compatible with the native Pictures folder location on both Windows and Linux. It even works with relocated custom folders.

---

</details>

### **Quick Subtitle Edit** · Script

> **Source:** Own script  

Real-time subtitle editor! Right from the player!

[Quick Subtitle Edit Demo.webm](https://github.com/user-attachments/assets/d96072f8-10e9-40c3-830e-fca1f4f00339)

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Some important details

- It has two usage modes:
  - **Native mode:**  (pencil button/Ctrl+Z) renders subtitles exactly as you see them on screen. Respects sizes, styles and fonts, even embedded ones, and even simple signs (like Crunchyroll subs and other fansubs), but don't use it on karaokes or very professional signs (as with very talented fansubs).
  - **OSD mode:**  (right-click the button/Ctrl+Shift+Z) shows subtitles in the OSD, i.e. written on screen. Useful to edit more complex subtitles that can't be properly rendered in native mode yet.

- Supports scenes with multiple lines at once. You can jump between them and edit them all at the same time, keeping changes visible and saving them all when you're done.

- It has safeguards that instantly pause the video, prevent showing the interface mid-edit and block dangerous keys while you edit.

- It also uses the new notifications to show loading and success messages.

- It includes a keybind legend for editing.

- Supports Latin script (includes ñ, accented vowels, ü, ¿¡), numbers and ES/US keyboard symbols.

- Interprets line breaks and supports holding keys down, from letters to arrow keys.

- It works by extracting the sub track and the on-screen fonts from the mkv (if you don't have them installed) to render authentically, loading them into the video without you noticing. If there are several lines, it creates files with the other lines to use as masks. At the end, all temporary files are automatically deleted and only the edited subtitle is kept (if you didn't edit anything, it gets deleted too).

---

</details>

### [**Autoload**](https://github.com/mpv-player/mpv/blob/master/TOOLS/lua/autoload.lua) · Script

> **Version:** [867990d](https://github.com/mpv-player/mpv/commit/867990d949e9ad99406e0f26e5528e95046b30a7) · Oct 15, 2026  

Automatically loads every video file in the folder into the playlist.

### [**DiscordRPC**](https://github.com/tnychn/mpv-discord) · Script

> **Version:** first and last (9224b11 · Oct 12, 2024, archived repo, no more updates) + Desuka modifications  

Discord Rich Presence integration. *(integrated with ModernX)*

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Differences from the base version

- Silent autostart: no more spamming every time you start a video.

- Uses the new notifications.

- Unique socket per instance: every new window you open will show in your Discord status and won't silently fail.

- Now the path to the .exe is portable, so you won't have to configure anything to use it.

---

</details>

### **Update Checker** · Script

> **Source:** Own script  

mpv Desuka update checker.

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Some important details

- Checks for updates on every start (can be turned on/off) and only notifies if it detects a newer version.

- Configurable (on/off and more) from `mpv desuka\portable_config\script-opts\update_checker.conf`.

- Manual check via `Alt+U` or from the advanced menu (Desuka > Check Updates), with animated indicator while it runs.

- Notifications in Spanish and English.

---

</details>

### **SubsDB** · Script

> **Source:** Own script

Automatic loading of external subtitles from the local SubsDB library (torrent streaming or local files opened from Seanime, plus local files opened directly in mpv).

<details><summary> ➡️ Click to expand ⬅️ </summary>

#### ⚙️ Some important details

- Reads the compact `out\mpv\index.json` generated by SubsDB on every build; the SubsDB server does not need to be running.
- For streaming/local playback launched from Seanime it uses the `subsdb-context` plugin (in the SubsDB repo), which writes the current `mediaId`/episode to `%TEMP%\subsdb-seanime-context.json`.
- Tracks are added as external tracks and shown in the ModernX menu under a "SubsDB subtitles" separator (version before group name); the active track is chosen by `mpv.conf` (`slang`/profiles).
- The loading toast shows language flags and the number of tracks per language.
- Configurable from `mpv desuka\portable_config\script-opts\subsdb.conf`: `language` (`auto` follows ModernX, or `es`/`en`), `enabled`, `languages`, `versions`, `include_official`, `include_fansubs`, `notify`, `index`.
- Required fonts are temporarily copied to `%TEMP%\subsdb-mpv\` and `sub-fonts-dir` is restored on exit. Result (or "no match") is shown via a ModernX toast.

---

</details>

### Custom Config · Settings

> **Source:** AnimeJaNai + Desuka modifications.  

AnimeJaNai handles the technical configuration automatically, and the custom modifications only touch behavior and aesthetic details.
All of this configured in: `mpv.conf`, `mpvnet.conf`, `input.conf` and `animejanai.conf`.

## 🎞️ Shader Comparisons

[Best encode vs AnimeJaNai V3.1 & V2 vs Anime4K](https://slow.pics/s/BOdM6ZwS)

> 📝 ***Best Encode:** The best encode that exists, according to Sneedex and SeaDex. I use the best version of the anime that exists so you can see the difference the shaders make, even though it's the best downloadable version.*  

> 📝 *I recommend using the Slider option, at the very bottom.*  

> 📝 *Pay special attention to backgrounds, close-ups and line art.*  

| Shaders | Sharpness | New artifacts introduced | Power required | Notes |
|-|-|-|-|-|
| AnimeJaNai Quality V2 | ★★★★★ | ★★★★ | ★★★★★ | The sharpest, but too much. It can generate many artifacts. |
| AnimeJaNai Balanced V2 | ★★★★ | ★★ | ★★★★ | The best balance between sharpness and artifacts, in my opinion. In motion you don't notice them, only glued to the screen with the frame paused. I recommend it if you watch anime at some distance and for big 4K screens. |
| AnimeJaNai Performance V2 | ★★★⯪ | ★ | ★★★ | Not as perfect on backgrounds and textures as Balanced V2, but keeps a good balance. |
| Anime4K Mode A | ★★★ | ★★★★★ | ☆ | Very sharp at zero power cost, but in exchange for a huge loss of detail in textures, backgrounds and sometimes irregular line art. |
| AnimeJaNai Balanced V3.1 (Sharp) | ★★ | ☆ | ★★★★ | The best balance between fidelity and sharpness. I recommend it as an alternative to Balanced V2. |
| AnimeJaNai Performance V3.1 (Sharp) | ★ | ☆ | ★★★ | — |
| AnimeJaNai Balanced V3.1 (Standard) | ☆ | ☆ | ★★★★ | — |
| AnimeJaNai Performance V3.1 (Standard) | ☆ | ☆ | ★★★ | — |

> 📝 *More ★ = more sharpness / more artifacts / more power. ☆ = none.*

> 📝 *AnimeJaNai V3.1 (Standard) variants don't improve sharpness; their job is to remove any artifacts the image may have.*

> 📝 *My favorites are AnimeJaNai Balanced V2 and AnimeJaNai Balanced V3.1 (Sharp). If your GPU limits you, drop to their Performance versions, and if even then you can't, Anime4K is always there.*

> 📝 *Real power needs depend on your screen resolution: a less powerful GPU is enough at lower resolutions.*

## ⌨️ Keybinds

> 📝 *Everything can be done from the interface.*

<details><summary>Click to expand</summary>

- `Right Click`, `Space` ➝ Pause  
- `↑` ➝ Volume up (+2)  
- `↓` ➝ Volume down (−2)  
- `Ctrl + ↑` ➝ Volume up (+10).
- `Ctrl + ↓` ➝ Volume down (−10).
- `Ctrl + Alt + ↑` ➝ Volume up (+50).
- `Ctrl + Alt + ↓` ➝ Volume down (−50).
- `→` ➝ Jump +5 seconds  
- `←` ➝ Jump −5 seconds  
- `Ctrl + →` ➝ Jump +85 seconds  
- `Ctrl + ←` ➝ Jump −85 seconds
- `Shift + →` ➝ Frame-step forward  
- `Shift + ←` ➝ Frame-step backward
- `1–6` ➝ Enable the different Anime4K modes  
- `0` ➝ Disable Anime4K  
- `Alt + 1 / 2 / 3` ➝ Enable AnimeJaNai V3.1 (Quality (Balanced) / Balanced / Performance) - Sharp variant enabled by default.
- `Ctrl + 1 / 2 / 3` ➝ Enable AnimeJaNai V2 (Quality / Balanced / Performance).
- `Ctrl + 4 / 5 / 6` ➝ Enable AnimeJaNai V1 SD for retro anime (Quality / Balanced / Performance).
- `Ctrl + 0` ➝ Disable AnimeJaNai
- `Ctrl + E` ➝ Open the AnimeJaNai menu  
- `Ctrl + J` ➝ Show which AnimeJaNai model is active  
- `D` ➝ Toggle Discord Rich Presence for the session.  
- `Ctrl + S` ➝ Take a screenshot of the video without subtitles, at native resolution.
- `S` ➝ Take a screenshot of the whole window (if subtitles or interface are visible, they're captured too, like a screenshot).
- `Ctrl + Z` ➝ Start the subtitle editor.
- `Ctrl + Shift + Z` ➝ Start the subtitle editor in OSD mode.
- `Alt + U` ➝ Check for mpv Desuka updates.
- `Ctrl + Right Click` ➝ Open the contextual menu with all settings
- `C` ➝ Open the mpvnet menu *(please don't touch anything or you might break the config 😭🙏🏻 and it'll be your fault, not mine)*

> 📝 *AnimeJaNai and Anime4K can be used together, but it's asking for trouble, better don't do it.*

</details>

## 🗺️ Roadmap

Future ideas: [ROADMAP.md](ROADMAP.md).  
Have an idea to keep improving mpv Desuka? Let me know in an issue.

## ☕ **SUPPORT MY WORK**

> If you like my work and want to say thank you, you can buy me a coffee :D\
> [![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/elgamereduard)
