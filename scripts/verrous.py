# Usage : ffmpeg -i debut.png -f rawvideo -pix_fmt rgb24 - | python3 -I verrous.py W H > out.rgb
# Élargit le cadre de levage pour que les verrous jaunes tombent pile sur les coins du conteneur.
import sys, numpy as np
W,H = int(sys.argv[1]), int(sys.argv[2])
a = np.frombuffer(sys.stdin.buffer.read(), np.uint8).reshape(H,W,3).astype(int)
src = a.copy()
X0, X1, XC, D = 870, 1630, 1249, 37
HAUT = 491                     # lignes au-dessus : cadre + câbles seulement (le conteneur commence à 492 sur les bords)
TOP, BAS = 491, 524            # lignes où les verrous passent devant le conteneur
# 1) cadre et câbles : moitié gauche vers la gauche, moitié droite vers la droite, poutre centrale élargie
a[0:HAUT, XC-D:XC+D] = src[0:HAUT, XC-D:XC+D]
a[0:HAUT, X0-D:XC-D] = src[0:HAUT, X0:XC]
a[0:HAUT, XC+D:X1+D] = src[0:HAUT, XC:X1]
def jaune(p):
    r,g,b = p[...,0],p[...,1],p[...,2]
    return (r>150)&(g>120)&(b<130)&(r-b>70)
# 2) bas des verrous : on efface l'ancien (conteneur recopié d'une zone propre), on le repose sur le coin
for vieux, nx, remplir in ((952, 915, lambda y,x: src[y,935] + (src[y,969]-src[y,935]) * (x-935) / 34),
                           (1547, 1584, lambda y,x: src[y, x-46])):
    boite = src[TOP:BAS, vieux-16:vieux+16]
    m = jaune(boite)
    for _ in range(2):
        m = m | np.roll(m,1,0) | np.roll(m,1,1) | np.roll(m,-1,1)
    for y in range(TOP, BAS):
        for x in range(vieux-16, vieux+16):
            a[y, x] = remplir(y, x)
    zone = a[TOP:BAS, nx-16:nx+16]
    zone[m] = boite[m]
sys.stdout.buffer.write(np.clip(a,0,255).astype(np.uint8).tobytes())
