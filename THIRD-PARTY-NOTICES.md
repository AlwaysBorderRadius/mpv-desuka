# Third-Party Notices · mpv Desuka

The original mpv Desuka work (scripts, configuration, shaders and documentation
authored for this project) is under the MIT License, see [LICENSE](LICENSE).
Every component below keeps its own license and copyright.

| Component | Files in this repo | License | Source (pin) |
|-|-|-|-|
| ModernX (zydezu fork + Desuka modifications) | `portable_config/scripts/modernx.lua`, `portable_config/scripts/flag-assets.lua`, `portable_config/script-opts/modernx.conf` | No license file in the fork. Origin of the fork chain (`maoiscat/mpv-osc-modern`) is LGPL-2.1 | [zydezu/ModernX @ 739a201](https://github.com/zydezu/ModernX/commit/739a201b15547cccf39cd37cd2e6b32d0ab623e3) · chain: [cyl0/ModernX](https://github.com/cyl0/ModernX) ← [maoiscat/mpv-osc-modern](https://github.com/maoiscat/mpv-osc-modern) (LGPL-2.1) |
| Thumbfast (+ Desuka modifications) | `portable_config/scripts/thumbfast.lua` | MPL-2.0 | [po5/thumbfast @ 0f711de](https://github.com/po5/thumbfast/commit/0f711de3138c9bd6718209d819ac54022c23ded2) |
| Autoload | `portable_config/scripts/autoload.lua` | GPL-2.0 (mpv `LICENSE.GPL`) | [mpv-player/mpv @ 867990d](https://github.com/mpv-player/mpv/commit/867990d949e9ad99406e0f26e5528e95046b30a7) |
| mpv-discord (+ Desuka modifications) | `portable_config/scripts/discord.lua`, `mpv-discord.exe` | MIT (Tony Chan, 2021) | [tnychn/mpv-discord @ 9224b11](https://github.com/tnychn/mpv-discord) (archived 2024, no further updates) |
| Anime4K shaders | `portable_config/shaders/` (+ `UPSTREAM`) | MIT (bloc97, 2019) | [bloc97/Anime4K](https://github.com/bloc97/Anime4K) (GLSL v4.0.1) |
| customscreenshot.lua (basis) | derived into `custom_screenshot_folder.lua` | No license declared upstream | [jonniek/mpv-scripts @ bc8bfe2](https://github.com/jonniek/mpv-scripts/commit/bc8bfe265cc45e51152acf885f7715339843dca7) (Apr 6, 2019) |
| screenshotfolder.lua (basis) | derived into `custom_screenshot_folder.lua` | No license declared upstream | [zydezu/mpvconfig @ f9b38cf](https://github.com/zydezu/mpvconfig/commit/f9b38cf6b55755ee27ff9f879cd44bb36798e65c) (Jul 10, 2026) |
| AnimeJaNai base + updater | not versioned here (external base); only `animejanai/animejanai.conf` slots are tracked | Custom license, no SPDX (`NOASSERTION` upstream) | [the-database/mpv-upscale-2x_animejanai](https://github.com/the-database/mpv-upscale-2x_animejanai) (v3.12.6) |
| AnimeJaNai V2 models (retired, preserved) | `animejanai/onnx/2x_AnimeJaNai_V2_*.onnx` | No separate license declared; bundled by upstream AJN | [2x_AnimeJaNai_V2_ModelsOnly.zip (AJN v2.0.0)](https://github.com/the-database/mpv-upscale-2x_animejanai/releases/download/2.0.0/2x_AnimeJaNai_V2_ModelsOnly.zip) |
| AnimeJaNai V3.1 / SD V1 models | `animejanai/onnx/*V3.1*.onnx`, `*SD_V1*.onnx` | No separate license declared; shipped with the AJN base | AJN base (see above) |
| Temporal Fix models | `animejanai/onnx/temporalfix_*.onnx` + `vs_temporalfix_LICENSE.txt` | Apache-2.0 (pifroggi, 2026) | License text in `animejanai/onnx/vs_temporalfix_LICENSE.txt` |
| mpv / mpvnet players | not versioned here (external base) | GPL-2.0-or-later | [mpv-player/mpv](https://github.com/mpv-player/mpv) |

Notes:
- "No license declared upstream" means the upstream repository ships no license
  file; rights remain with its authors. Attribution is kept in the file headers
  (`Upstream:` pins, `Mix of` comments). If an upstream adds a license later,
  this file follows it.
- "Pin" = commit verified in the step-0 audit of `/release`.
