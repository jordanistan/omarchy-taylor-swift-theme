#!/bin/bash
# Taylor Swift: The Eras Collection - uninstaller.
#
# Removes everything install.sh added: the 13 themes, the eras command, the
# Hyprland module and its require line, the .zshrc line, the menu block, the
# shell glass block, the hook and the autoswitch service. It edits out only its
# own marked lines, so changes you made to those files since stay.
# If an era is active it switches back to the theme you had before installing.
#
#   ./uninstall.sh [--keep-themes]

set -euo pipefail

CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}
STATE=${XDG_STATE_HOME:-$HOME/.local/state}
DATA=${XDG_DATA_HOME:-$HOME/.local/share}/taylor-eras
KEEP_THEMES=0
[[ ${1:-} == --keep-themes ]] && KEEP_THEMES=1

say() { printf '\033[35m✦\033[0m %s\n' "$*"; }

# Leave any era first, so nothing is left pointing at removed files.
cur=$(tr -d '[:space:]' <"$STATE/omarchy/current/theme.name" 2>/dev/null || echo "")
if [[ $cur == taylor-swift* && $KEEP_THEMES == 0 ]]; then
  prev=""
  first=$(command ls -1 "$DATA/backups" 2>/dev/null | head -1 || true)
  [[ -n $first ]] && prev=$(cat "$DATA/backups/$first/previous-theme" 2>/dev/null || true)
  [[ -z $prev || $prev == taylor-swift* ]] && prev=tokyo-night
  say "Switching back to $prev"
  omarchy-theme-set "$prev" || true
fi

systemctl --user disable --now taylor-eras-autoswitch.service 2>/dev/null || true
rm -f "$CONFIG/systemd/user/taylor-eras-autoswitch.service"
systemctl --user daemon-reload 2>/dev/null || true

# Shell glass block (before removing the eras command that manages it).
ST=$CONFIG/omarchy/shell.toml
if [[ -f $ST ]] && grep -q '>>> taylor-eras glass' "$ST"; then
  tmp=$(mktemp)
  awk '/^# >>> taylor-eras glass/{skip=1;next} /^# <<< taylor-eras glass/{skip=0;next} !skip' "$ST" >"$tmp"
  sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$tmp"
  cat "$tmp" >"$ST"; rm -f "$tmp"
fi

# Marked lines.
HL=$CONFIG/hypr/hyprland.lua
[[ -f $HL ]] && sed -i -e '/-- Taylor Swift: The Eras Collection (remove with uninstall.sh)/d' -e '/^require("hypr.taylor-eras")$/d' "$HL"
[[ -f $HOME/.zshrc ]] && sed -i '/taylor-eras\/greeting.zsh.*# taylor-eras$/d' "$HOME/.zshrc"

MENU=$CONFIG/omarchy/extensions/omarchy-menu.jsonc
if [[ -f $MENU ]]; then
  python3 - "$MENU" <<'PY'
import re, sys
p = sys.argv[1]
t = open(p).read()
t = re.sub(r"  // >>> taylor-eras menu.*?  // <<< taylor-eras menu <<<\n?", "", t, flags=re.S)
open(p, "w").write(t)
PY
fi

rm -f "$HOME/.local/bin/eras" "$CONFIG/hypr/taylor-eras.lua" "$CONFIG/omarchy/hooks/theme-set.d/50-taylor-eras"
rm -rf "$CONFIG/taylor-eras"

if [[ $KEEP_THEMES == 0 ]]; then
  for d in "$CONFIG"/omarchy/themes/taylor-swift*/; do
    [[ -f $d/.taylor-eras ]] && rm -rf "$d"
  done
fi

hyprctl reload >/dev/null 2>&1 || true
say "Uninstalled. Backups are kept in $DATA/backups (delete that folder when you no longer need them)."
