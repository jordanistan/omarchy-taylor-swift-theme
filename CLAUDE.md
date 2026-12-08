# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

This repo is a Taylor Swift–inspired Omarchy desktop theme. `build.md` (local only, gitignored) is the original brief, `README.md` is the user-facing summary, and `docs/CONFIGURATION.md` explains how the pieces fit together.

Target system: Omarchy 4.x, which uses a Lua Hyprland config (`~/.config/hypr/hyprland.lua`, `hl.config`, `hl.animation`, `hl.curve`, `hl.layer_rule`) and the Quickshell bar. Don't write hyprlang `.conf` syntax.

## Commands

```bash
python3 tools/palettes.py            # regenerate every themes/*/colors.toml from the PALETTES table
python3 tools/palettes.py --check    # contrast check only (fg >= 7:1, accent/ANSI >= 3:1)
omarchy agent look theme themes/<slug> --out /tmp/x.png   # render and validate one theme without applying it
./install.sh [--themes-only] [--no-apply]                 # idempotent install to ~/.config
./uninstall.sh [--keep-themes] | ./rollback.sh [--list|<stamp>]
tools/fetch-wallpapers.sh            # re-download backgrounds (gitignored) from wallpapers.tsv
bash -n local/bin/eras && luac -p local/hypr/taylor-eras.lua   # syntax checks
hyprctl configerrors                 # must print nothing after install or `eras fx ...`
```

There's no test suite. To validate, run the contrast check and `omarchy agent look theme` on each theme, then `./install.sh --no-apply` and `hyprctl configerrors`. Confirm live values with `hyprctl getoption ...`.

## Architecture

There are two separate layers. Keep them separate.

1. **`themes/<slug>/`** holds the distributable Omarchy themes, 13 of them (`taylor-swift` plus `taylor-swift-<era>`). Each contains only `colors.toml` and `backgrounds/`. Omarchy generates every app's config from `colors.toml` through `$OMARCHY_PATH/default/themed/*.tpl`, so don't add generated files like `ghostty.conf` or `neovim.lua`: a shipped file replaces the generated one. `colors.toml` is generated: edit `tools/palettes.py`, not the TOML. `hyprland_active_border` holds a gradient spec (`"#a #b #c 45deg"`).
2. **`local/`** is the optional advanced layer. It's gated on `~/.local/state/omarchy/current/theme.name` starting with `taylor-swift`, so it does nothing for other themes.
   - `local/hypr/taylor-eras.lua` is loaded by a `require("hypr.taylor-eras")` line appended to the user's `hyprland.lua`, which puts it after their `looknfeel.lua`. It `dofile`s the current theme's generated `hyprland.lua` so the era border wins, then applies the effects profile (`FX` in `~/.config/taylor-eras/config`).
   - `local/bin/eras` is the CLI used by the menu, the hook and the greeting. `eras sync` manages a marked alpha-only block in `~/.config/omarchy/shell.toml` and renders `starship.base.toml` (`@ACCENT@` placeholders) from the active `colors.toml`.
   - `local/hooks/50-taylor-eras` is a theme-set hook. It runs `eras sync` and `hyprctl reload`.
   - `local/menu/eras-menu.json` is merged into `~/.config/omarchy/extensions/omarchy-menu.jsonc` between `// >>> taylor-eras` markers. The parser is strict `JSON.parse` after stripping comments, so no trailing commas. Actions run through `bash -lc` and use `"$HOME/.local/bin/eras"`.

When adding an era, update four places: `PALETTES` in `tools/palettes.py`, `ERAS` in `local/bin/eras`, `local/menu/eras-menu.json`, and `wallpapers.tsv` plus `ATTRIBUTION.md`.

## Rules

- Back up any user file before changing it. `install.sh` records each backup in a manifest that `rollback.sh` replays. Edits to user files must be single marked lines or blocks that `uninstall.sh` can strip.
- Ask before any `sudo` command or package install. The fonts (Cormorant, Playfair, Inter), `playerctl` and `cava` are not installed. Never use curl-pipe-shell.
- Don't publish to GitHub without explicit approval.
- Backgrounds are scenery and motifs from Wallhaven. Never use photos of Taylor Swift, album art, logos, other franchises' characters, or lyrics, including in ASCII art and greeting text. Record each image's source in `wallpapers.tsv` and `ATTRIBUTION.md`. When picking images, look at them on a contact sheet rather than choosing by file names or numbers.
- Keep terminals readable for daily development work. Fullscreen windows must stay opaque.
