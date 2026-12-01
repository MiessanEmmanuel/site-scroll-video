# Usage : ffmpeg -i debut.png -f rawvideo -pix_fmt rgb24 - | python3 -I pose.py W H x0 x1 ybas dx dy | ffmpeg ... fin.png
# Déplace le bloc (conteneur + cadre + câbles) de la pile jusqu'au camion, câbles prolongés vers le haut.
import sys, numpy as np
W,H,x0,x1,ybas,dx,dy = map(int, sys.argv[1:8])
a = np.frombuffer(sys.stdin.buffer.read(), np.uint8).reshape(H,W,3).astype(int).copy()
fond = np.median(a[:, 100:700], axis=1)                     # couleur du fond ligne par ligne
bloc = a[0:ybas+1, x0:x1].copy()
fb = fond[0:ybas+1, None, :]
masque = np.abs(bloc - fb).sum(2) > 24                       # seulement l'objet
a[0:ybas+1, x0:x1] = fond[0:ybas+1, None, :]                 # efface le bloc de la pile
# colle le bloc décalé
for r in range(ybas+1):
    y = r + dy
    if y >= H: break
    ligne = a[y, x0+dx:x1+dx]
    m = masque[r]
    ligne[m] = bloc[r][m]
# câbles : prolonge la ligne du haut sur les dy premières lignes
m0 = masque[0]
for y in range(dy):
    a[y, x0+dx:x1+dx][m0] = bloc[0][m0]
sys.stdout.buffer.write(np.clip(a,0,255).astype(np.uint8).tobytes())
