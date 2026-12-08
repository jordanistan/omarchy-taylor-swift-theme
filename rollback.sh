#!/bin/bash
# Taylor Swift: The Eras Collection - rollback.
#
# Restores the exact files an install run backed up (hyprland.lua, .zshrc,
# omarchy-menu.jsonc, ...) and the theme you had before it, then removes
# everything else that install added.
#
#   ./rollback.sh            back to how things were before the first install
#   ./rollback.sh --list     list backups
#   ./rollback.sh <stamp>    undo to the state before that install

set -euo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DATA=${XDG_DATA_HOME:-$HOME/.local/share}/taylor-eras
say() { printf '\033[35m✦\033[0m %s\n' "$*"; }
die() { printf '\033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }

[[ -d $DATA/backups ]] || die "no backups in $DATA/backups"
if [[ ${1:-} == --list ]]; then
  for b in "$DATA"/backups/*/; do
    printf '%s  previous theme: %s  files: %s\n' "$(basename "$b")" "$(cat "$b/previous-theme")" "$(grep -c '^saved' "$b/manifest" || true)"
  done
  exit 0
fi

stamp=${1:-$(command ls -1 "$DATA/backups" | head -1)}
B=$DATA/backups/$stamp
[[ -f $B/manifest ]] || die "no backup $stamp (see --list)"

# The earliest backup holds the original files; a later one may hold files
# that already contained our lines. Restoring <stamp> means: put back every
# file as it was before that run.
say "Rolling back to before $stamp"
"$REPO/uninstall.sh" --keep-themes >/dev/null || true

while IFS=$'\t' read -r kind path; do
  case $kind in
    saved)
      mkdir -p "$(dirname "$path")"
      cp -a "$B/files$path" "$path"
      say "restored $path"
      ;;
  esac
done <"$B/manifest"

for d in "${XDG_CONFIG_HOME:-$HOME/.config}"/omarchy/themes/taylor-swift*/; do
  [[ -f $d/.taylor-eras ]] && rm -rf "$d"
done

prev=$(cat "$B/previous-theme" 2>/dev/null || true)
[[ -z $prev || $prev == taylor-swift* ]] && prev=tokyo-night
omarchy-theme-set "$prev" || true
hyprctl reload >/dev/null 2>&1 || true
say "Rolled back. The backup stays in $B."
