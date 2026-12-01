# Third-Party Notices · mpv Desuka

The original mpv Desuka work (scripts, configuration, shaders and documentation
authored for this project) is under the MIT License, see [LICENSE](LICENSE).
Every component below keeps its own license and copyright.

| Component | License | Source |
|-|-|-|
| ModernX (zydezu fork + Desuka modifications) | No license file in the fork. Origin of the fork chain (`maoiscat/mpv-osc-modern`) is LGPL-2.1 | [zydezu/ModernX](https://github.com/zydezu/ModernX) |
| Thumbfast (+ Desuka modifications) | MPL-2.0 | [po5/thumbfast](https://github.com/po5/thumbfast) |
| Autoload | GPL-2.0 (mpv `LICENSE.GPL`) | [mpv-player/mpv](https://github.com/mpv-player/mpv) |
| mpv-discord (+ Desuka modifications) | MIT | [tnychn/mpv-discord](https://github.com/tnychn/mpv-discord) (archived 2024, no further updates) |
| Anime4K shaders | MIT | [bloc97/Anime4K](https://github.com/bloc97/Anime4K) |
| customscreenshot.lua (basis of the mix) | No license declared upstream | [jonniek/mpv-scripts](https://github.com/jonniek/mpv-scripts) |
| screenshotfolder.lua (basis of the mix) | No license declared upstream | [zydezu/mpvconfig](https://github.com/zydezu/mpvconfig) |
| AnimeJaNai base + updater | Custom license, no SPDX (upstream `NOASSERTION`) | [the-database/mpv-upscale-2x_animejanai](https://github.com/the-database/mpv-upscale-2x_animejanai) |
| AnimeJaNai V2 / V3.1 / SD V1 models | No separate license declared; shipped with the AJN base (V2 retired upstream, preserved here) | [the-database/mpv-upscale-2x_animejanai](https://github.com/the-database/mpv-upscale-2x_animejanai/releases) |
| Temporal Fix models | Apache-2.0, see `animejanai/onnx/vs_temporalfix_LICENSE.txt` | [the-database/mpv-upscale-2x_animejanai](https://github.com/the-database/mpv-upscale-2x_animejanai/releases) |
| mpv / mpvnet players | GPL-2.0-or-later | [mpv-player/mpv](https://github.com/mpv-player/mpv) |

Notes:
- "No license declared upstream" means the upstream repository ships no license
  file; rights remain with its authors. Attribution is kept in the file headers
  (`Upstream:` pins, `Mix of` comments). If an upstream adds a license later,
  this file follows it.
- Exact pins live where they are audited: `Upstream:` headers in the code and
  `Version:` lines in the READMEs (step-0 audit of `/release`).
