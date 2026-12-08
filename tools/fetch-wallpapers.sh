#!/bin/bash
# Re-download every theme background listed in wallpapers.tsv from Wallhaven.
# Use this after cloning: the backgrounds aren't committed (see ATTRIBUTION.md).
set -euo pipefail
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
grep -v '^#' "$REPO/wallpapers.tsv" | while IFS=$'\t' read -r theme file id _; do
  out=$REPO/themes/$theme/backgrounds/$file.jpg
  [[ -f $out ]] && continue
  mkdir -p "$(dirname "$out")"
  url=$(curl -fsS "https://wallhaven.cc/api/v1/w/$id" | jq -r '.data.path')
  tmp=$(mktemp --suffix=".${url##*.}")
  curl -fsSL "$url" -o "$tmp"
  if [[ $url == *.png ]]; then magick "$tmp" -quality 92 "$out"; else mv "$tmp" "$out"; fi
  rm -f "$tmp"
  echo "✦ $theme/$file.jpg"
  sleep 1.5
done
