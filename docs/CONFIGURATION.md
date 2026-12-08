# Configuration

## Where things live after install

| Path | What it is | Owner |
|---|---|---|
| `~/.config/omarchy/themes/taylor-swift*/` | the 13 themes (a `.taylor-eras` marker file shows they were installed by this project) | this project |
| `~/.config/hypr/taylor-eras.lua` | compositor effects | this project |
| `~/.local/bin/eras` | the Eras utility | this project |
| `~/.config/taylor-eras/config` | `FX`, `GREETING`, `AUTOSWITCH` settings | yours (kept on reinstall) |
| `~/.config/taylor-eras/{fastfetch.jsonc,eras-logo.txt,starship.base.toml,greeting.zsh}` | terminal pieces | this project |
| `~/.config/taylor-eras/starship.toml` | generated from `starship.base.toml` on each era change | generated |
| `~/.config/omarchy/hooks/theme-set.d/50-taylor-eras` | runs `eras sync` and `hyprctl reload` on every theme change | this project |
| `~/.config/systemd/user/taylor-eras-autoswitch.service` | music follower (installed but not enabled) | this project |
| `~/.local/share/taylor-eras/backups/<stamp>/` | backups and a manifest for each install run | this project |

## How it fits into Omarchy

- `colors.toml` is the single source of truth for each theme. `hyprland_active_border` holds a gradient spec (`"#a #b #c 45deg"`), which Omarchy's `hyprland.lua` template turns into a Hyprland gradient. No generated app config is shipped, so every app Omarchy themes stays in sync automatically.
- `taylor-eras.lua` runs last, after your `looknfeel.lua`. It first checks `~/.local/state/omarchy/current/theme.name` and returns at once unless that's a `taylor-swift*` theme. If an era is active, it re-applies the theme's `hyprland.lua` so the era's border wins over your own border settings, then sets blur, shadow, rounding, opacity and animations for the current profile.
- The shell reads `~/.config/omarchy/shell.toml` after the theme's file, and keys in it win. `eras sync` adds or removes a marked block that only changes background alpha values, never colors. It skips the block if you already define any of those tables yourself, and leaves it out under PERFORMANCE because there's no blur behind it.

## Effects profiles

| | MAX | BALANCED | PERFORMANCE |
|---|---|---|---|
| Gaps (in/out) | 6 / 14 | 5 / 12 | 4 / 10 |
| Border | 3px, rotating gradient | 2px | 2px |
| Rounding | 14 | 12 | 10 |
| Blur | size 7, 3 passes | size 5, 2 passes | off |
| Glow (shadow) | range 32 | range 18 | off |
| Inactive windows | 90% opacity, slight dim | 94% | opaque |
| Animations | full speed | 15% faster | 40% faster |

To fine-tune, edit the `profiles` table in `local/hypr/taylor-eras.lua` and run `./install.sh --no-apply`.

On this laptop's Intel UHD 620, MAX runs smoothly at 1080p. The rotating border redraws continuously, so on battery BALANCED is the better choice.

## Adding or changing an era

1. Edit the palette in `tools/palettes.py`, then run it. It rewrites every `colors.toml` and fails if contrast drops too low.
2. Add backgrounds to `themes/<slug>/backgrounds/` as `N-name.jpg`, at least 1920x1080, and add a row to `wallpapers.tsv` and `ATTRIBUTION.md`.
3. Check it: `omarchy agent look theme themes/<slug>`.
4. Add the era to `ERAS` in `local/bin/eras` and to `local/menu/eras-menu.json`.
5. Run `./install.sh --no-apply`.

## Not included (and why)

- **Custom QML bar or lock-screen layout**: the bar and lock screen are Omarchy's own Quickshell components. This project themes them through `colors.toml` and `shell.toml` and doesn't fork their QML, so Omarchy updates keep working. A bar widget showing the current era could be added as an Omarchy shell plugin.
- **Decorative fonts** (Cormorant Garamond, Playfair Display, Inter): not installed on this system. Installing them needs `pacman`/AUR, which is left for you to approve.
- **CAVA visualizer, cursor and icon themes, animated wallpapers**: these need extra packages or assets that aren't installed yet.
