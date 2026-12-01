# Usage : ffmpeg -i clip.mp4 -f rawvideo -pix_fmt rgb24 - | python3 -I accroche.py dossier_png  (régler X0, X1, COL, ECART et les numéros d images pour chaque clip)
# Garde le palonnier accroché au conteneur pendant la pose (images 91 à 116), puis le fait remonter (images ajoutées).
import sys, subprocess, numpy as np
OUT = sys.argv[1]
W, H = 1912, 1080
X0, X1 = 1170, 1680          # bande du palonnier et de ses câbles
FOND = (60, 580)             # zone de fond vide, mêmes lignes
COL = 1426                   # colonne au centre du conteneur
ECART = 37                   # écart normal palonnier ↔ haut du conteneur quand il est accroché
HAUT_CORPS, BAS_CORPS = 140, 44   # BAS inclut les verrous jaunes

def mesure(a):
    px = a[:, COL]
    orange = (px[:, 0] > 170) & (px[:, 1] < 130) & (px[:, 2] < 90)
    top = int(np.argmax(orange)) if orange.any() else None
    dark = (px[:, 0] < 90) & (px[:, 1] < 90) & (px[:, 2] < 90)
    ys = np.nonzero(dark[:top])[0] if top else np.nonzero(dark)[0]
    return top, (int(ys.max()) if len(ys) else None)

def deplace(a, sp, cible, top):
    a = a.copy()
    t0, t1 = sp - HAUT_CORPS, sp + BAS_CORPS
    corps = a[t0:t1, X0:X1].copy()
    cables = a[0:t0, X0:X1].copy()
    larg = X1 - X0
    fin = min(t1, top - 1)                         # ne jamais effacer le haut du conteneur
    fond = a[0:fin, FOND[0]:FOND[0] + larg].copy()
    teinte = fond.reshape(-1, 3).mean(0)
    a[0:fin, X0:X1] = fond
    dy = cible - sp
    n0 = t0 + dy
    idx = (np.arange(n0) * t0 / n0).astype(int)
    a[0:n0, X0:X1] = cables[idx]
    zone = a[n0:n0 + corps.shape[0], X0:X1]
    masque = np.abs(corps.astype(int) - teinte).sum(2) > 36   # seulement le métal, pas le fond autour
    zone[masque] = corps[masque]
    return a

def ecrit(a, n):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-i', '-',
                    f'{OUT}/f_{n:03d}.png'], input=a.astype(np.uint8).tobytes(), check=True)

fs = W * H * 3; f = 0; n = 0; derniere = None; pose = None
while True:
    b = sys.stdin.buffer.read(fs)
    if len(b) < fs: break
    f += 1
    a = np.frombuffer(b, np.uint8).reshape(H, W, 3)
    if f >= 117:
        derniere = a; continue
    if f >= 91:
        top, sp = mesure(a)
        a = deplace(a, sp, top - ECART, top)
        pose = (top, sp)
    n += 1; ecrit(a, n)

# remontée du palonnier : 20 images, du conteneur posé jusqu'à sa place de l'image de fin
top, _ = mesure(derniere)
_, sp_fin = mesure(derniere)
depart, arrivee = top - ECART, sp_fin
for k in range(1, 21):
    u = k / 20; e = u * u * (3 - 2 * u)
    n += 1; ecrit(deplace(derniere, sp_fin, round(depart + (arrivee - depart) * e), top), n)
print(n, 'images ; pose', pose, '; fin', top, sp_fin)
