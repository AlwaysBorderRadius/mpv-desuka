<div align="center">

# ✨MPVNET DESUKA (EN)✨

</div>

**mpvnet desuka** is a custom build of mpvnet made to watch anime in the best possible quality and comfort.  
It upscales to 4k the original image using real-time shaders, without losing any details in the background or textures, while eliminating the most noticeable artifacts that may be present. It also includes a modern interface and extra features, making it a complete and easy-to-use player, unlike the base mpv/mpvnet. 

> 📝 *Also suitable for movies and series.*

<img width="2674" height="1383" alt="Captura de pantalla (427)" src="https://github.com/user-attachments/assets/195fad87-b80a-42a7-88ba-d2e7e4601df4" />

### 🎞️ Comparisons

| Scenarios | Best Encode* vs AnimeJaNai V2 UC vs Anime4k Mode A (the sharpest ones) |
|-|-|
| Close-ups | [Link](https://slow.pics/c/Cb703Qla) |
| Backgrounds and Textures | [Link](https://slow.pics/c/AR9TAsPZ) |

> 📝 ***Best Encode:** The best encode available according to Sneedex and SeaDex.*  

| Shaders | Extra Comparisons |
|-|-|
| Best Encode vs AnimeJaNai V3 C vs AnimeJaNai V2 UC vs Anime4k Mode A | [Link](https://slow.pics/c/XJtobDb0) |
| Best Encode vs AnimeJaNai V3 C vs AnimeJaNai V3 Sharp SUC / UC / C vs AnimeJaNai V2 UC | [Link](https://slow.pics/c/3Cz5SCTY) |
| Best Encode vs Anime4k Mode A vs AnimeJaNai V2 SUC vs AnimeJaNai V2 UC | [Link](https://slow.pics/c/QgO4Wf5i) |

> 📝 *If you have a hard time seeing the differences between, for example, the 2nd and 4th, 5th... screenshots, use the Slider option.*  

### My recommendation:  

| Recommended Option | Shader and Model | Use cases |
|-|-|-|
| Option 1 | AnimeJaNai V2 UC | The sharpest, without being excessive (in my opinion, AnimeJaNai V2 C is too much). |
| Option 2 | AnimeJaNai V3 Sharp C > UC > SUC | Recommended if you are more purist and want a good balance between sharpness and fidelity. |
| Option 3 | AnimeJaNai V2 SUC > Anime4k | Recommended if you want more sharpness, but are limited by your GPU. (Both options blur the backgrounds a little, especially Anime4k). |
| Option 4 | AnimeJaNai V3 C > UC > SUC | Recommended if you are really purist and only want to polish the image and remove all the artifacts that the encoding may have. |

## 🧰 Installation

> 🪟 **Made for Windows**  
> 💻 *Although it also works on Linux using WINE or Proton.*

1. **Extract** the `mpvnet desuka` folder wherever you want.  
   - Recommended: `C:\Program Files\mpvnet desuka` or `C:\APPs\mpvnet desuka` if you’re special like me.

2. If you saved it in a different path:
   - Go to `portable_config/script-opts/discord.conf`
   - Edit the line: `binary_path=C:\Program Files\mpvnet desuka\mpv-discord.exe`

3. For **AMD GPUs**:
   - Open `mpvnet desuka > ctrl+E > Global Settings`
   - Change `Upscaling Backend` from `TensorRT` to `DirectML`

4. In **NVIDIA GPUs RTX**:
   - The first time you load any **AnimeJaNai** model, a terminal window will pop up. Don’t panic, the engine is creating a `.engine` profile for your PC.
   
- Keep in mind AnimeJaNai is heavy: every time you enable it, it’ll take a few seconds to apply.  
  Pause the video before switching models, and do not maximize nor enter full screen while the shader is still loading.

- The AnimeJaNai build of mpvnet is very "sensitive", so treat it with care.  
  If it’s doing something like loading a model or fading the interface, wait until it finishes before doing something else like seeking backward/forward.

5. Now it’s time to learn the **keybinds** so you can actually fully use it :)  
Also check the **changelog** (very interesting!) and the **documentation** + the documentation of what's included if you want to know more.

### 🧯 Troubleshooting

- If AnimeJaNai doesn’t work (no load or no visible effect):  
  ➝ Delete all `.engine` files in `mpvnet desuka/animejanai/onnx` (only for NVIDIA RTX GPUs).

- If mpvnet or the interface freezes:  
  ➝ Open Task Manager and kill the mpvnet and mpv-discord.exe processes.  

## 📖 Documentation

### 🔧 Recommended Requirements

- **AnimeJaNai**:

| Model | GPU |
|-|-|
| Compact (C) | RTX 4090 |
| Ultra Compact (UC) | RTX 3080 |
| Super Ultra Compact (SUC) | RTX 3060 |

- **Anime4K** *(lighter)*:

| Your Screen Resolution | Mode | GPU |
|-|-|-|
| 4K | Any Mode | Mid-high to high-end GPU |
| 1080p | Any Mode | Mid-low to mid-range GPU |

### 🧩 What's included?

| | Tipo | Descripción |
|-|-|-|
| [**AnimeJaNai V2 & V3**](https://github.com/the-database/mpv-upscale-2x_animejanai) | Shader ONNX | Remasters the image to 4K, drastically increasing the level of detail and sharpness while removing artifacts, but in some cases it may look strange in scenes with blur or chromatic aberration. V3: Recommended for purists. Remasters the image to 4K, maintaining all the details, fixing the line art, removing jagged edges and other artifacts that may be present, while preserving the original effects of blur, dithering, chromatic aberration... Although it's hard to see the difference. On the other hand, the Sharp version offers the same thing, but with a little more sharpness. |
| [**Anime4K**](https://github.com/h5mcbox/anime4k) | Shader GLSL | Sharpens and removes artifacts, but softens the image a lot, losing some background and texture details. |
| [**autoload**](https://github.com/mpv-player/mpv/blob/master/TOOLS/lua/autoload.lua) | Script | Automatically loads all video files in the folder into the playlist. |
| [**modernX**](https://github.com/zydezu/ModernX) | Script | Modern mpvnet interface with custom modifications. *(Using the most maintained branch.)* |
| [**thumbfast**](https://github.com/po5/thumbfast) | Script | Displays thumbnails on the progress bar, just like YouTube. *(Using a previous commit to fix a bug.)* |
| [**DiscordRPC**](https://github.com/tnychn/mpv-discord) | Script |  Discord Rich Presence integration. |
| **Custom Config** | Configuración | Custom player behavior, through modifications to: mpv.conf, mpvnet.conf, input.conf, animejanai.conf, and script-opts. Sources: [Ref1](https://github.com/the-database/mpv-upscale-2x_animejanai) · [Ref2](https://github.com/Tsubajashi/mpv-settings) |
| [**mpvnet**](https://github.com/the-database/mpv-upscale-2x_animejanai) | Base player | AnimeJaNai modified version of mpvnet. |

### ⌨️ Keybinds

- `Right Click`, `Space` ➝ Pause  
- `Ctrl + Right Click` ➝ Opens contextual menu with all settings  
- `Ctrl + E` ➝ Opens AnimeJaNai menu  
- `Ctrl + J` ➝ Shows which AnimeJaNai model is active  
- `C` ➝ Opens mpvnet menu *(please don’t mess around or you might break the config 😭🙏🏻 and it’ll be your fault, not mine)*  
- `Ctrl + 1 / 2 / 3` ➝ Enable AnimeJaNai V2 (C / UC / SUC)
- `Ctrl + 4 / 5 / 6` ➝ Enable AnimeJaNai V3 Sharp (C / UC / SUC)
- `Ctrl + 7 / 8` ➝ Empty AnimeJaNai profiles, in case you want to chain several models into a new profile from the AnimeJaNai menu.
- `Ctrl + 7` ➝ Enable AnimeJaNai V1 SD Beta  
- `Shift + 1 / 2 / 3` ➝ Enable AnimeJaNai V3 (C / UC / SUC)  
- `Ctrl + 0` ➝ Disable AnimeJaNai  
- `1–6` ➝ Enable different Anime4K modes  
- `0` ➝ Disable Anime4K  
- `D` ➝ Toggle Discord Rich Presence  
- `S` ➝ Take screenshots from the player  
- `Up` ➝ Volume +2  
- `Down` ➝ Volume −2  
- `Shift + Up` ➝ Volume +50  
- `Shift + Down` ➝ Volume −50  
- `Right` ➝ Jump +5 seconds  
- `Left` ➝ Jump −5 seconds  
- `Ctrl + Right` ➝ Jump +85 seconds  
- `Ctrl + Left` ➝ Jump −85 seconds
- `Shift + Right` ➝ Frame-step forward  
- `Shift + Left` ➝ Frame-step backward  

> 📝 *You technically can use AnimeJaNai and Anime4K together, but that’s ilegal. Don’t.*

### ⚙️ Additional Notes

- Saving the current **volume level** for the next session is disabled by default.  
  → To enable it, open `mpvnet.conf` and change `remember-volume=no` to `yes`.  

- The **“watch later”** feature is disabled by default.  
  → To enable it, open `mpv.conf`, change `resume-playback=no` to `yes` and uncomment `watch-later-options=start`.

- Some buttons in the interface have **dual functions**:  
  → **Right Click** = primary action  
  → **Left Click** = alternate action

- Audio and subtitle tracks will load automatically in this order, regardless of their position (you can change it in `mpv.conf`):  
  → **Audio:** `Japanese`, `English`, `Spanish`, etc.  
  → **Subtitles:** `Spanish`, `Latin Spanish`, `English`, etc.

- You may want to change the language (of just few words) from `Spanish` to `English`:
   → Go to `script-opts/modernx.conf` and add/change `language=es` to `en`.

<div align="center">

## ☕ **SUPPORT MY WORK**

> If you like my work and want to say thank you, you can buy me a coffee :D\
> [![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/elgamereduard)

---

<div align="center">

### 🇪🇸 MADE IN (S)PAIN 🇪🇸

</div>
