#!/bin/zsh
# Usage : [LD=1920] [MW=760 MX=.5] [DEPART=1] zsh fond.zsh dossier_png_source dossier_sortie RRGGBB [haut]
# LD = largeur ordinateur (défaut 1600 ; mettre la largeur native de la vidéo pour rester net).
# MW = téléphone en recadrage portrait pleine hauteur, MW px de large, centré sur MX (0 → 1) : pas d agrandissement, donc net.
# DEPART = numéro de la première image (pour exporter plusieurs morceaux à la suite dans le même dossier).
# Ramène le fond de chaque image sur la couleur cible (gain par canal = médiane de points du fond),
# écrit desktop (1600 px, toutes les images) et mobile (960 px, une sur deux) en WebP f_0001.webp…
# Points mesurés : les bords (par défaut) ; « haut » = seulement la bande du haut et le haut du bord gauche
# (quand le sol est plus foncé que le mur, ou que l'objet touche le bas / la droite).
# La médiane ignore les quelques points tombés sur l'objet (objet qui entre par le haut, etc.).
set -e
SRC="$1"; OUT="$2"; HEX="$3"; MODE="${4:-bords}"
TR=$((16#${HEX[1,2]})); TG=$((16#${HEX[3,4]})); TB=$((16#${HEX[5,6]}))
CWEBP=$(command -v cwebp || echo /opt/homebrew/bin/cwebp)
mkdir -p "$OUT/desktop" "$OUT/mobile"; TMP=$(mktemp -d)
med() { printf "%s\n" "$@" | sort -n | awk '{a[NR]=$1} END{print (NR%2 ? a[(NR+1)/2] : (a[NR/2]+a[NR/2+1])/2)}'; }
LD=${LD:-1600}; i=$(( ${DEPART:-1} - 1 ))
for f in "$SRC"/*.png; do
  i=$((i+1))
  W=$(ffprobe -v error -select_streams v -show_entries stream=width -of csv=p=0 "$f"); H=$(ffprobe -v error -select_streams v -show_entries stream=height -of csv=p=0 "$f")
  pts=()
  if [[ $MODE == haut ]]; then
    for k in 0 1 2 3 4 5 6 7 8; do pts+=("$(( k * (W-60) / 8 )):0"); done
    for k in 1 2 3; do pts+=("0:$(( k * H / 10 ))"); done
  else
    for k in 0 1 2 3 4; do pts+=("$(( k * (W-60) / 4 )):0" "$(( k * (W-60) / 4 )):$((H-60))"); done
    pts+=("0:$((H/2))" "$((W-60)):$((H/2))")
  fi
  rs=(); gs=(); bs=()
  for xy in $pts; do
    v=$(ffmpeg -v error -i "$f" -vf "crop=60:60:${xy%:*}:${xy#*:},scale=1:1:flags=area" -f rawvideo -pix_fmt rgb24 - | xxd -p)
    rs+=($((16#${v[1,2]}))); gs+=($((16#${v[3,4]}))); bs+=($((16#${v[5,6]})))
  done
  g=$(awk -v tr=$TR -v tg=$TG -v tb=$TB -v r=$(med $rs) -v gg=$(med $gs) -v b=$(med $bs) 'BEGIN{printf "rr=%.4f:gg=%.4f:bb=%.4f", tr/r, tg/gg, tb/b}')
  n=$(printf "%04d" $i)
  ffmpeg -v error -y -i "$f" -vf "colorchannelmixer=$g,scale=$LD:-2:flags=lanczos" "$TMP/d_$n.png"
  "$CWEBP" -quiet -q 78 "$TMP/d_$n.png" -o "$OUT/desktop/f_$n.webp"
  if (( i % 2 == 1 )); then mn=$(printf "%04d" $(( (i+1)/2 )))
    if [[ -n $MW ]]; then mv="crop=$MW:ih:$(awk -v w=$W -v mw=$MW -v x=${MX:-.5} "BEGIN{c=w*x-mw/2; if(c<0)c=0; if(c>w-mw)c=w-mw; printf \"%d\", c}"):0"; else mv="scale=960:-2:flags=lanczos"; fi
    ffmpeg -v error -y -i "$f" -vf "colorchannelmixer=$g,$mv" "$TMP/m_$mn.png"
    "$CWEBP" -quiet -q 74 "$TMP/m_$mn.png" -o "$OUT/mobile/f_$mn.webp"
  fi
  echo "$n $g"
done
echo "ordinateur : $(ls "$OUT/desktop" | wc -l | tr -d ' ') images, $(du -sh "$OUT/desktop" | cut -f1)"
echo "téléphone  : $(ls "$OUT/mobile" | wc -l | tr -d ' ') images, $(du -sh "$OUT/mobile" | cut -f1)"
