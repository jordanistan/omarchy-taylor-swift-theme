#!/bin/bash
# Taylor Swift: The Eras Collection - installer.
#
#   ./install.sh                 themes + local advanced layer, then apply the main theme
#   ./install.sh --themes-only   only the 13 Omarchy themes (the distributable part)
#   ./install.sh --no-apply      install but keep the current theme
#
# Idempotent: run it again to update. Every user file it changes is backed up
# first to ~/.local/share/taylor-eras/backups/<timestamp>/ (see rollback.sh).
# Needs no root and installs no packages.

set -euo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}
STATE=${XDG_STATE_HOME:-$HOME/.local/state}
DATA=${XDG_DATA_HOME:-$HOME/.local/share}/taylor-eras
THEMES_DIR=$CONFIG/omarchy/themes
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP=$DATA/backups/$STAMP
MARK="# taylor-eras"

THEMES_ONLY=0
APPLY=1
for a in "$@"; do
  case $a in
    --themes-only) THEMES_ONLY=1 ;;
    --no-apply) APPLY=0 ;;
    -h | --help) sed -n '2,12s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

say() { printf '\033[35m✦\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*" >&2; }
die() { printf '\033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }

backup() {
  # backup <file>: copy once per run, record in the manifest.
  local f=$1
  [[ -e $f ]] || { echo "absent	$f" >>"$BACKUP/manifest"; return 0; }
  grep -qF "	$f" "$BACKUP/manifest" 2>/dev/null && return 0
  local dest=$BACKUP/files${f}
  mkdir -p "$(dirname "$dest")"
  cp -a "$f" "$dest"
  echo "saved	$f" >>"$BACKUP/manifest"
}

# 1. Detect ------------------------------------------------------------------
command -v omarchy-theme-set >/dev/null || die "Omarchy not found (omarchy-theme-set missing)"
OMARCHY_VERSION=$(omarchy version 2>/dev/null || cat "${OMARCHY_PATH:-/usr/share/omarchy}/version" 2>/dev/null || echo unknown)
HYPR_VERSION=$(hyprctl version -j 2>/dev/null | jq -r '.tag // .version // "unknown"' 2>/dev/null || echo unknown)
PREV_THEME=$(tr -d '[:space:]' <"$STATE/omarchy/current/theme.name" 2>/dev/null || echo "")
say "Omarchy $OMARCHY_VERSION · Hyprland $HYPR_VERSION · current theme: ${PREV_THEME:-none}"
[[ -f $CONFIG/hypr/hyprland.lua ]] || [[ $THEMES_ONLY == 1 ]] ||
  die "this installer targets Omarchy's Lua Hyprland config (~/.config/hypr/hyprland.lua); use --themes-only"

mkdir -p "$BACKUP"
{
  echo "# taylor-eras backup $STAMP"
  echo "# omarchy $OMARCHY_VERSION, hyprland $HYPR_VERSION"
} >"$BACKUP/info"
echo "$PREV_THEME" >"$BACKUP/previous-theme"
: >"$BACKUP/manifest"

# 2. Wallpapers aren't in git (see ATTRIBUTION.md): fetch any that are missing.
if ! grep -v '^#' "$REPO/wallpapers.tsv" | while IFS=$'\t' read -r t f _ _; do [[ -f $REPO/themes/$t/backgrounds/$f.jpg ]] || exit 1; done; then
  say "Downloading wallpapers from Wallhaven (first install only)..."
  "$REPO/tools/fetch-wallpapers.sh" >/dev/null || die "wallpaper download failed; run tools/fetch-wallpapers.sh to see why"
fi

# 3. Validate the themes before touching anything ---------------------------
python3 "$REPO/tools/palettes.py" --check >/dev/null || die "palette contrast check failed (tools/palettes.py --check)"
for t in "$REPO"/themes/*/; do
  n=$(command ls "$t/backgrounds" 2>/dev/null | wc -l)
  [[ -f $t/colors.toml && $n -ge 1 ]] || die "$(basename "$t") is missing colors.toml or backgrounds"
done

# 4. Themes -------------------------------------------------------------------
mkdir -p "$THEMES_DIR"
for t in "$REPO"/themes/*/; do
  slug=$(basename "$t")
  dest=$THEMES_DIR/$slug
  if [[ -d $dest && ! -f $dest/.taylor-eras ]]; then
    warn "$dest exists and was not installed by this project; skipping it"
    continue
  fi
  mkdir -p "$dest"
  rsync -a --delete --exclude .taylor-eras "$t" "$dest/"
  echo "$STAMP" >"$dest/.taylor-eras"
  echo "theme	$dest" >>"$BACKUP/manifest"
done
say "Installed 13 themes into $THEMES_DIR"

if [[ $THEMES_ONLY == 1 ]]; then
  [[ $APPLY == 1 ]] && omarchy-theme-set taylor-swift
  say "Done (themes only). Pick an era with: omarchy theme switcher"
  exit 0
fi

# 5. Local advanced layer -----------------------------------------------------
# 4a. Files we own outright.
install -Dm755 "$REPO/local/bin/eras" "$HOME/.local/bin/eras"
install -Dm644 "$REPO/local/hypr/taylor-eras.lua" "$CONFIG/hypr/taylor-eras.lua"
install -Dm755 "$REPO/local/hooks/50-taylor-eras" "$CONFIG/omarchy/hooks/theme-set.d/50-taylor-eras"
install -Dm644 "$REPO/local/systemd/taylor-eras-autoswitch.service" "$CONFIG/systemd/user/taylor-eras-autoswitch.service"
mkdir -p "$CONFIG/taylor-eras"
for f in fastfetch.jsonc eras-logo.txt starship.base.toml greeting.zsh; do
  install -m644 "$REPO/local/terminal/$f" "$CONFIG/taylor-eras/$f"
done
if [[ ! -f $CONFIG/taylor-eras/config ]]; then
  printf 'FX=max\nGREETING=full\nAUTOSWITCH=off\n' >"$CONFIG/taylor-eras/config"
fi
systemctl --user daemon-reload 2>/dev/null || true

# 4b. One line in hyprland.lua.
HL=$CONFIG/hypr/hyprland.lua
if ! grep -qF 'require("hypr.taylor-eras")' "$HL"; then
  backup "$HL"
  printf '\n-- Taylor Swift: The Eras Collection (remove with uninstall.sh) %s\nrequire("hypr.taylor-eras")\n' "$MARK" >>"$HL"
  say "Hooked taylor-eras.lua into hyprland.lua"
fi

# 4c. One line in .zshrc, before your own fastfetch block if there is one.
ZRC=$HOME/.zshrc
ZLINE="[[ -r \"\${XDG_CONFIG_HOME:-\$HOME/.config}/taylor-eras/greeting.zsh\" ]] && source \"\${XDG_CONFIG_HOME:-\$HOME/.config}/taylor-eras/greeting.zsh\" $MARK"
if [[ -f $ZRC ]] && ! grep -qF "$MARK" "$ZRC"; then
  backup "$ZRC"
  if grep -q 'FASTFETCH_SHOWN' "$ZRC"; then
    anchor=$(grep -n 'FASTFETCH_SHOWN' "$ZRC" | head -1 | cut -d: -f1)
    # Insert above the comment header of that block if there is one.
    prev=$((anchor - 1))
    while ((prev > 0)) && sed -n "${prev}p" "$ZRC" | grep -q '^#'; do prev=$((prev - 1)); done
    sed -i "$((prev + 1))i $ZLINE" "$ZRC"
  else
    printf '\n%s\n' "$ZLINE" >>"$ZRC"
  fi
  say "Added the Eras greeting to ~/.zshrc"
elif [[ ! -f $ZRC ]]; then
  warn "no ~/.zshrc; add this line to your shell rc for the greeting: $ZLINE"
fi

# 4d. Eras entries in the Omarchy menu.
MENU=$CONFIG/omarchy/extensions/omarchy-menu.jsonc
backup "$MENU"
python3 - "$MENU" "$REPO/local/menu/eras-menu.json" <<'PY'
import json, os, re, sys
path, src = sys.argv[1], sys.argv[2]
BEGIN, END = "  // >>> taylor-eras menu (managed by install.sh) >>>", "  // <<< taylor-eras menu <<<"
text = open(path).read() if os.path.exists(path) else "{\n}\n"
# Remove a previous block.
text = re.sub(re.escape(BEGIN) + r".*?" + re.escape(END) + r"\n?", "", text, flags=re.S)

def strip_jsonc(s):
    out, i, n, in_str = [], 0, len(s), False
    while i < n:
        c = s[i]
        if in_str:
            out.append(c)
            if c == "\\": out.append(s[i + 1]); i += 1
            elif c == '"': in_str = False
        elif c == '"': in_str = True; out.append(c)
        elif s.startswith("//", i):
            while i < n and s[i] != "\n": i += 1
            continue
        elif s.startswith("/*", i):
            i = s.index("*/", i) + 2; continue
        else: out.append(c)
        i += 1
    return "".join(out)

existing = json.loads(strip_jsonc(text) or "{}")
entries = json.load(open(src))
clash = [k for k in entries if k in existing]
if clash:
    sys.exit("menu ids already used in " + path + ": " + ", ".join(clash))
body = ",\n".join("  " + json.dumps(k) + ": " + json.dumps(v, ensure_ascii=False) for k, v in entries.items())
if existing:
    body += ","
block = BEGIN + "\n" + body + "\n" + END + "\n"
i = text.index("{") + 1
text = text[:i] + "\n" + block + text[i:].lstrip("\n")
json.loads(strip_jsonc(text))  # must still parse
open(path, "w").write(text)
PY
say "Added the Eras menu (Omarchy menu → Eras, or run: eras)"

# 6. Validate and apply -------------------------------------------------------
luac -p "$CONFIG/hypr/taylor-eras.lua" 2>/dev/null || command -v luac >/dev/null || true
"$HOME/.local/bin/eras" sync || true
if [[ $APPLY == 1 ]]; then
  omarchy-theme-set taylor-swift
else
  hyprctl reload >/dev/null 2>&1 || true
fi
errs=$(hyprctl configerrors 2>/dev/null | sed '/^\s*$/d' || true)
if [[ -n $errs && $errs != "no errors" ]]; then
  warn "Hyprland reported config errors:"
  echo "$errs" >&2
  warn "Run ./rollback.sh to undo, or ./uninstall.sh"
  exit 1
fi
say "Hyprland config is clean"
echo "$STAMP" >"$DATA/last-install"
say "Welcome to your next era. Backup: $BACKUP"
