#!/bin/zsh
# Découpe une vidéo en images WebP pour le scroll.
# Usage : zsh extraire.sh clip.mp4 frames/passage [prefixe=p]
#   → frames/passage/desktop/p_0001.webp… (24 i/s, 1600 px) et frames/passage/mobile/… (12 i/s, 960 px)
# On passe par PNG puis cwebp (marche même si ffmpeg n'a pas libwebp).
set -e
CLIP="$1"; OUT="$2"; PRE="${3:-p}"
[[ -f "$CLIP" && -n "$OUT" ]] || { echo "usage: extraire.sh clip.mp4 dossier_sortie [prefixe]"; exit 1; }
CWEBP=$(command -v cwebp || echo /opt/homebrew/bin/cwebp)
TMP=$(mktemp -d)
mkdir -p "$TMP/d" "$TMP/m" "$OUT/desktop" "$OUT/mobile"
ffmpeg -v error -y -i "$CLIP" -vf "fps=24,scale=1600:-2" "$TMP/d/${PRE}_%04d.png"
ffmpeg -v error -y -i "$CLIP" -vf "fps=12,scale=960:-2"  "$TMP/m/${PRE}_%04d.png"
for f in "$TMP"/d/*.png; do "$CWEBP" -quiet -q 78 "$f" -o "$OUT/desktop/$(basename "$f" .png).webp" & done; wait
for f in "$TMP"/m/*.png; do "$CWEBP" -quiet -q 74 "$f" -o "$OUT/mobile/$(basename "$f" .png).webp" & done; wait
echo "ordinateur : $(ls "$OUT/desktop" | wc -l | tr -d ' ') images, $(du -sh "$OUT/desktop" | cut -f1)"
echo "téléphone  : $(ls "$OUT/mobile"  | wc -l | tr -d ' ') images, $(du -sh "$OUT/mobile"  | cut -f1)"
echo "PNG intermédiaires (pour détourer si besoin) : $TMP"
