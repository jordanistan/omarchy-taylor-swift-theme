# ✦ Taylor Swift: The Eras Collection for Omarchy

A Taylor Swift–inspired desktop for [Omarchy](https://omarchy.org): **13 themes** (a main theme plus one for each of the 12 album eras), each with its own palette, gradient window border and four wallpapers. An optional effects layer adds frosted glass, a glowing rotating border, smooth animations, an era switcher and a themed terminal greeting.

![All 13 eras](docs/previews/all-eras.jpg)

> Unofficial fan project, not affiliated with Taylor Swift or her labels. It contains no album art, no lyrics and no photos of her. Each era comes through color, scenery and motifs: stars, snakes, butterflies, sparkles, bracelet beads and the number 13.

## Quick install

You need Omarchy 4.x (Hyprland with Lua config). No root, no extra packages, no `curl | bash`.

```bash
git clone https://github.com/jordanistan/omarchy-taylor-swift-theme.git
cd omarchy-taylor-swift-theme
./install.sh
```

That's all. The first run downloads the wallpapers, installs the 13 themes and the effects layer, and switches you to the main theme. Open a new terminal to see the greeting.

| Want | Run |
|---|---|
| Only the themes, without effects, greeting or menu | `./install.sh --themes-only` |
| Install but keep your current theme for now | `./install.sh --no-apply` |
| Update later | `git pull && ./install.sh` (safe to re-run) |
| Remove everything | `./uninstall.sh` |
| Put your files back exactly as they were | `./rollback.sh` |

The installer backs up every file it touches to `~/.local/share/taylor-eras/backups/`. It changes exactly three of your files, adding one marked line or block to each: `~/.config/hypr/hyprland.lua`, `~/.zshrc` and `~/.config/omarchy/extensions/omarchy-menu.jsonc`.

## Switching eras

- **Omarchy menu → Eras**: every era, plus *Surprise me*, the effects profiles, presentation mode, greeting style and *Follow the music*.
- **Omarchy's theme switcher**: all 13 themes appear there as well.
- **The terminal**:

```bash
eras list                     # ✦ marks the active era
eras set red                  # debut, fearless, speak-now, red, 1989, rep, lover,
                              # folklore, evermore, midnights, ttpd, showgirl, main
eras next | prev | random
eras fx max|balanced|performance
eras present on|off           # screenshot mode: MAX effects, notifications muted
eras greeting full|line|off
eras autoswitch on|off        # follow the Taylor Swift album that's playing (needs playerctl)
```

## What's built into every theme

Each theme is a standard Omarchy theme (`colors.toml` plus `backgrounds/`). Omarchy generates every app's colors from its palette, so the whole desktop matches:

- **Terminals**: Ghostty, Alacritty, Kitty and Foot, with a full 16-color ANSI palette tuned for readability
- **Editors and tools**: Neovim, VS Code, Helix, btop, tmux, lazygit and Claude Code
- **Desktop**: the Omarchy bar, launcher, menus, notifications, volume and brightness OSD, clipboard picker, polkit dialog, lock screen, login screen and boot splash
- **Apps**: GTK and Qt apps, Chromium, Obsidian, and the keyboard backlight color
- **Hyprland**: a three-color gradient border on the active window

Text contrast is checked automatically: foreground at **7:1** or better, and the accent and terminal colors at **3:1** or better.

## The effects layer (optional)

It's installed by default and only active while one of these themes is on. Switch to any other theme and your own Hyprland look comes back untouched.

| | **MAX** (default) | **BALANCED** | **PERFORMANCE** |
|---|---|---|---|
| Frosted blur on windows, bar and popups | strong | medium | off |
| Glow around the focused window (accent color) | wide | soft | off |
| Gradient border | 3px, slowly rotating | 2px | 2px |
| Rounded corners | 14 | 12 | 10 |
| Inactive windows | 90% opacity, slight dim | 94% | opaque |
| Animations | full | 15% faster | 40% faster |

Every profile includes custom animation curves: an "encore" pop-in for opening windows, a "curtain" close, slide-and-fade workspace changes, and fades on the bar and popups. Fullscreen apps always stay fully opaque, and machines that render on the CPU drop to PERFORMANCE automatically.

The layer also includes:

- **Frosted shell**: semi-transparent notifications, launcher, menus, tooltips and the lock-screen card.
- **Terminal greeting**: *"Welcome to your next era."* on a Fastfetch card with an original sparkle-and-13 logo and bracelet-bead row. It shows the era, OS, kernel, uptime, CPU, GPU, memory, disk and display.
- **Era prompt (Starship)**: lavender prompt symbol, pink git branch and gold directory, recolored for whichever era is active. Your own `starship.toml` isn't touched.
- **Follow the music** (off by default): when a Taylor Swift album plays in Spotify or any other MPRIS player, the desktop switches to that era. It needs `playerctl`.

## The 13 themes

*The previews show each theme's colors over its first wallpaper, with the bar, a focused terminal and an unfocused window.*

### The Eras Collection (main theme)

`taylor-swift` · dark · accent `#BA9CF5`

The flagship: Midnights meets Lover. A deep violet night with lavender, Lover pink and 1989 blue lights, plus starlight gold for warmth.

![The Eras Collection (main theme) preview](docs/previews/taylor-swift.jpg)

![The Eras Collection (main theme) palette](docs/swatches/taylor-swift.png)

| | |
|---|---|
| Background / text | `#100D1F` / `#F4EAF7` (contrast checked to 7:1 or better) |
| Window border gradient | #BA9CF5 → #FF8BCB → #91D5F5 |
| Terminal ANSI | red `#E8577A` · yellow `#E8D5A3` · green `#66B89B` · cyan `#91D5F5` · blue `#8FA8F7` · magenta `#FF8BCB` |
| Wallpapers | pink galaxy, Carina nebula, stars through pine trees, violet starfield |

![The Eras Collection (main theme) wallpapers](docs/wallpapers/taylor-swift.jpg)

### Debut

`taylor-swift-debut` · dark · accent `#3FC1A5`

Teal and emerald with a country feel: green pastures, old oak avenues and butterflies.

![Debut preview](docs/previews/taylor-swift-debut.jpg)

![Debut palette](docs/swatches/taylor-swift-debut.png)

| | |
|---|---|
| Background / text | `#0B1716` / `#E8F3EC` (contrast checked to 7:1 or better) |
| Window border gradient | #3FC1A5 → #9BE3C9 → #E3CF8A |
| Terminal ANSI | red `#E0656B` · yellow `#E3CF8A` · green `#66C78E` · cyan `#5FD3C4` · blue `#6FB3D9` · magenta `#C79BD9` |
| Wallpapers | glass butterfly, oak avenue, monarch on leaves, farm fence |

![Debut wallpapers](docs/wallpapers/taylor-swift-debut.jpg)

### Fearless

`taylor-swift-fearless` · dark · accent `#E8C77A`

Champagne gold and warm ivory, like sparkling lights at golden hour.

![Fearless preview](docs/previews/taylor-swift-fearless.jpg)

![Fearless palette](docs/swatches/taylor-swift-fearless.png)

| | |
|---|---|
| Background / text | `#17130D` / `#F7EEDC` (contrast checked to 7:1 or better) |
| Window border gradient | #F2D58A → #E8C77A → #F7EEDC |
| Terminal ANSI | red `#E27365` · yellow `#F2D58A` · green `#A9C77D` · cyan `#8FCBC0` · blue `#8FB0D9` · magenta `#D9A0B8` |
| Wallpapers | gold bokeh, golden dust, sunset grass, wheat field |

![Fearless wallpapers](docs/wallpapers/taylor-swift-fearless.jpg)

### Speak Now

`taylor-swift-speak-now` · dark · accent `#B57BE8`

Royal purple fantasy: enchanted violet forests and a moonlit castle.

![Speak Now preview](docs/previews/taylor-swift-speak-now.jpg)

![Speak Now palette](docs/swatches/taylor-swift-speak-now.png)

| | |
|---|---|
| Background / text | `#130B21` / `#F1E8FA` (contrast checked to 7:1 or better) |
| Window border gradient | #7B3FC4 → #B57BE8 → #E3B0F7 |
| Terminal ANSI | red `#E8608A` · yellow `#E8CB8A` · green `#7CC79B` · cyan `#7FC9DE` · blue `#8D9DF2` · magenta `#D08AF0` |
| Wallpapers | violet forest, enchanted path, moonlit castle, purple dusk |

![Speak Now wallpapers](docs/wallpapers/taylor-swift-speak-now.jpg)

### Red

`taylor-swift-red` · dark · accent `#E0435A`

Crimson, rust and amber, with autumn leaves in warm vintage light.

![Red preview](docs/previews/taylor-swift-red.jpg)

![Red palette](docs/swatches/taylor-swift-red.png)

| | |
|---|---|
| Background / text | `#180C0E` / `#F5E9E2` (contrast checked to 7:1 or better) |
| Window border gradient | #C62D50 → #E8834A → #E8B86A |
| Terminal ANSI | red `#E8485F` · yellow `#E8B86A` · green `#9CBF7A` · cyan `#8CC3BC` · blue `#8AA6D6` · magenta `#D88AA6` |
| Wallpapers | ember leaf, red maple, autumn path, dark maple |

![Red wallpapers](docs/wallpapers/taylor-swift-red.jpg)

### 1989

`taylor-swift-1989` · dark · accent `#91D5F5`

Sky blue and seafoam: coastlines, a city skyline and Polaroid sunsets.

![1989 preview](docs/previews/taylor-swift-1989.jpg)

![1989 palette](docs/swatches/taylor-swift-1989.png)

| | |
|---|---|
| Background / text | `#0D1724` / `#EAF4FA` (contrast checked to 7:1 or better) |
| Window border gradient | #91D5F5 → #F2D88A → #E6A0D6 |
| Terminal ANSI | red `#EF6F7C` · yellow `#F2D88A` · green `#7FD1A8` · cyan `#91D5F5` · blue `#7AA9F2` · magenta `#E6A0D6` |
| Wallpapers | coastal sunset, violet shore, skyline, seagull |

![1989 wallpapers](docs/wallpapers/taylor-swift-1989.jpg)

### Reputation

`taylor-swift-reputation` · dark · accent `#4FD18B`

Near-black with metallic silver and emerald neon, and snakes in every wallpaper but one.

![Reputation preview](docs/previews/taylor-swift-reputation.jpg)

![Reputation palette](docs/swatches/taylor-swift-reputation.png)

| | |
|---|---|
| Background / text | `#08080C` / `#E6E8EA` (contrast checked to 7:1 or better) |
| Window border gradient | #C8CDD2 → #4FD18B → #1B7A4E |
| Terminal ANSI | red `#E5484D` · yellow `#D9C27A` · green `#4FD18B` · cyan `#5CC8C0` · blue `#7E9BD9` · magenta `#B48AD9` |
| Wallpapers | silver serpent, emerald viper, black scales, neon tunnel |

![Reputation wallpapers](docs/wallpapers/taylor-swift-reputation.jpg)

### Lover

`taylor-swift-lover` · light · accent `#C4357C`

A light theme in pastel pink, lavender and sky blue: cotton-candy clouds and dreamy sunsets.

![Lover preview](docs/previews/taylor-swift-lover.jpg)

![Lover palette](docs/swatches/taylor-swift-lover.png)

| | |
|---|---|
| Background / text | `#FFF3F8` / `#3A2440` (contrast checked to 7:1 or better) |
| Window border gradient | #FF8BCB → #BA9CF5 → #91D5F5 |
| Terminal ANSI | red `#C42F55` · yellow `#A8710F` · green `#2E8A5E` · cyan `#1C7F9E` · blue `#3D63C4` · magenta `#B03C9C` |
| Wallpapers | pink clouds, cotton-candy sky, lavender blossom, pastel palm |

![Lover wallpapers](docs/wallpapers/taylor-swift-lover.jpg)

### Folklore

`taylor-swift-folklore` · dark · accent `#C9C9C4`

Grayscale and quiet: fog, tall pines and bare branches, with nothing loud.

![Folklore preview](docs/previews/taylor-swift-folklore.jpg)

![Folklore palette](docs/swatches/taylor-swift-folklore.png)

| | |
|---|---|
| Background / text | `#131312` / `#E6E6E1` (contrast checked to 7:1 or better) |
| Window border gradient | #E6E6E1 → #8F8F89 → #E6E6E1 |
| Terminal ANSI | red `#C98A86` · yellow `#C9BC92` · green `#9DB39A` · cyan `#9AB8B6` · blue `#9AA8BF` · magenta `#B3A0B8` |
| Wallpapers | fog pines, silver forest, tall woods, bare branches |

![Folklore wallpapers](docs/wallpapers/taylor-swift-folklore.jpg)

### Evermore

`taylor-swift-evermore` · dark · accent `#D9914A`

Warm browns and amber: autumn forests and a cabin with one window lit.

![Evermore preview](docs/previews/taylor-swift-evermore.jpg)

![Evermore palette](docs/swatches/taylor-swift-evermore.png)

| | |
|---|---|
| Background / text | `#18120D` / `#F2E6D8` (contrast checked to 7:1 or better) |
| Window border gradient | #D9914A → #E0B56A → #8A5A36 |
| Terminal ANSI | red `#D9694F` · yellow `#E0B56A` · green `#9BAF72` · cyan `#88B3A6` · blue `#8FA3C2` · magenta `#C4939C` |
| Wallpapers | lit cabin, amber woods, copper forest, autumn road |

![Evermore wallpapers](docs/wallpapers/taylor-swift-evermore.jpg)

### Midnights

`taylor-swift-midnights` · dark · accent `#9D8CF5`

Midnight blue and violet, with a crescent moon and the Milky Way.

![Midnights preview](docs/previews/taylor-swift-midnights.jpg)

![Midnights palette](docs/swatches/taylor-swift-midnights.png)

| | |
|---|---|
| Background / text | `#0B1028` / `#E9E6FA` (contrast checked to 7:1 or better) |
| Window border gradient | #18244D → #9D8CF5 → #E8D5A3 |
| Terminal ANSI | red `#EF6F8E` · yellow `#E8D5A3` · green `#7ACFAE` · cyan `#7FC4F0` · blue `#8299F5` · magenta `#C78CF0` |
| Wallpapers | crescent moon, moon in cloud, Milky Way, violet sky |

![Midnights wallpapers](docs/wallpapers/taylor-swift-midnights.jpg)

### The Tortured Poets Department

`taylor-swift-tortured-poets` · light · accent `#5C4F42`

A light, dark-academia theme in ivory and charcoal ink: typewriters and old libraries.

![The Tortured Poets Department preview](docs/previews/taylor-swift-tortured-poets.jpg)

![The Tortured Poets Department palette](docs/swatches/taylor-swift-tortured-poets.png)

| | |
|---|---|
| Background / text | `#F4EFE4` / `#26231F` (contrast checked to 7:1 or better) |
| Window border gradient | #26231F → #7A7268 → #26231F |
| Terminal ANSI | red `#9E3B32` · yellow `#8A6A14` · green `#4E6B3A` · cyan `#2F6B6B` · blue `#3D527A` · magenta `#7A4466` |
| Wallpapers | typewriter keys, writer's desk, long-room library, old books |

![The Tortured Poets Department wallpapers](docs/wallpapers/taylor-swift-tortured-poets.jpg)

### The Life of a Showgirl

`taylor-swift-showgirl` · dark · accent `#FF8A3D`

Theatrical orange and gold with emerald accents: spotlights, a gilded hall and a red-velvet theatre.

![The Life of a Showgirl preview](docs/previews/taylor-swift-showgirl.jpg)

![The Life of a Showgirl palette](docs/swatches/taylor-swift-showgirl.png)

| | |
|---|---|
| Background / text | `#150F0B` / `#FBEFE3` (contrast checked to 7:1 or better) |
| Window border gradient | #FF8A3D → #F2C35C → #3FC48A |
| Terminal ANSI | red `#EF5A5A` · yellow `#F2C35C` · green `#3FC48A` · cyan `#5CCFC0` · blue `#7FA6E8` · magenta `#E67FB5` |
| Wallpapers | stage lights, spotlight, golden hall, red theatre |

![The Life of a Showgirl wallpapers](docs/wallpapers/taylor-swift-showgirl.jpg)

## Wallpapers and credits

The wallpapers are scenery photos and artwork from [Wallhaven](https://wallhaven.cc). They belong to their photographers and artists and are **not stored in this repo**: `install.sh` downloads them using `wallpapers.tsv`. [ATTRIBUTION.md](ATTRIBUTION.md) lists the source of every image.

To use your own, drop `.jpg` files into `~/.config/omarchy/themes/<theme>/backgrounds/` and cycle through them with Omarchy's background switcher.

## More

- [docs/CONFIGURATION.md](docs/CONFIGURATION.md): where everything is installed, how it hooks into Omarchy, tuning the profiles, adding an era
- `tools/palettes.py`: the single source for every palette, with a built-in contrast check

Made for Omarchy with ✦
