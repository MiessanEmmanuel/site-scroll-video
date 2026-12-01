# Usage : ffmpeg -i debut.png -f rawvideo -pix_fmt rgb24 - | python3 -I anime.py W H dossier_png
# Animation sans IA : le bloc (cadre + conteneur) est découpé une fois et déplacé image par image.
# Rigide, stable, net : seul le bloc bouge, rien d'autre n'est recalculé.
import sys, subprocess, numpy as np
W, H, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
X0, X1, YB, YC = 856, 1644, 753, 494      # bloc : colonnes, dernière ligne, haut du conteneur (cadre au-dessus)
DXF, DYF, LEVE = 758, 352, 90              # déplacement final, hauteur de levage
a = np.frombuffer(sys.stdin.buffer.read(), np.uint8).reshape(H, W, 3).astype(np.int16)
fond = np.median(a[:, 100:700], axis=1).astype(np.int16)
bloc = a[0:YB+1, X0:X1].copy()
masque = np.abs(bloc - fond[0:YB+1, None, :]).sum(2) > 24
decor = a.copy(); decor[0:YB+1, X0:X1] = fond[0:YB+1, None, :]     # la scène sans le bloc
cad = masque.copy(); cad[YC:] = False                                # le cadre (+ câbles)
con = masque.copy(); con[:YC] = False                                # le conteneur
def ease(u):
    u = min(max(u, 0.0), 1.0); return u*u*(3-2*u)
def colle(img, part, dx, dy, cables):
    for r in range(YB+1):
        y = r + dy
        if 0 <= y < H:
            m = part[r]
            if m.any():
                ligne = img[y, X0+dx:X1+dx]; ligne[m] = bloc[r][m]
    if cables and dy > 0:                                            # câbles prolongés jusqu'en haut
        m0 = part[0]
        for y in range(0, dy): img[y, X0+dx:X1+dx][m0] = bloc[0][m0]
def ecrit(img, n):
    subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-i','-',
                    f'{OUT}/f_{n:03d}.png'], input=img.astype(np.uint8).tobytes(), check=True)
N_POSE, N_TOT = 118, 150
n = 0
for f in range(N_TOT):
    if f < N_POSE:
        t = f
        dx = round(DXF * ease((t - 14) / 70))
        dy = round(-LEVE * ease(t / 24) + (DYF + LEVE) * ease((t - 68) / 46))
        img = decor.copy(); colle(img, masque, dx, dy, True)
    else:                                                            # le cadre se décroche et remonte, sort par le haut
        u = (f - N_POSE + 1) / (N_TOT - N_POSE)
        dyc = round(DYF - 900 * (u*u))
        img = decor.copy(); colle(img, con, DXF, DYF, False); colle(img, cad, DXF, dyc, True)
    n += 1; ecrit(img, n)
print(n, 'images')
