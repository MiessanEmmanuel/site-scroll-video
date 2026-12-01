# Intégration au scroll — patrons de code

Base de référence : l'`index.html` de ton dernier projet fait avec ce skill, s'il existe.

## Bibliothèques (versions figées)
```html
<script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/ScrollTrigger.min.js"></script>
<script src="https://unpkg.com/lenis@1.1.13/dist/lenis.min.js"></script>
```
```js
gsap.registerPlugin(ScrollTrigger);
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const mobile = matchMedia('(max-width: 820px)').matches;
const phone = mobile && (matchMedia('(pointer: coarse)').matches || /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent));
if (!reduce && window.Lenis) {
  const lenis = window.lenis = new Lenis({ lerp: .09 });
  lenis.on('scroll', ScrollTrigger.update);
  gsap.ticker.add(t => lenis.raf(t * 1000));
  gsap.ticker.lagSmoothing(0);
  ScrollTrigger.addEventListener('refresh', () => lenis.resize());
}
```
CSS : `html.lenis{height:auto} .lenis.lenis-smooth{scroll-behavior:auto!important}` et `data-lenis-prevent` sur les menus/dialogues qui défilent.

## 1. Séquence d'images dans un canvas (scène épinglée)
```js
const SEQ = { count: phone ? 68 : 135, src: i => `frames/${phone ? 'mobile' : 'desktop'}/f_${String(i + 1).padStart(4, '0')}.webp` };
const canvas = document.getElementById('film'), ctx = canvas.getContext('2d');
const frames = []; let hasFrames = false, lastDrawn = -1; const state = { p: 0 };
function sizeCanvas() { const d = Math.min(devicePixelRatio || 1, 2);
  canvas.width = canvas.clientWidth * d; canvas.height = canvas.clientHeight * d; lastDrawn = -1; draw(); }
function draw() {
  if (!hasFrames) return;
  const i = Math.min(SEQ.count - 1, Math.round(state.p * (SEQ.count - 1)));
  if (i === lastDrawn) return;
  let img = frames[i], exact = true;
  for (let k = i; (!img || !img.naturalWidth) && k >= 0; k--) { img = frames[k]; exact = false; }  // image de secours
  if (!img || !img.naturalWidth) return;
  const s = Math.min(canvas.width / img.naturalWidth, canvas.height / img.naturalHeight);           // contain
  const w = img.naturalWidth * s, h = img.naturalHeight * s;
  ctx.clearRect(0, 0, canvas.width, canvas.height);
  ctx.drawImage(img, (canvas.width - w) / 2, (canvas.height - h) / 2, w, h);
  lastDrawn = exact ? i : -1;
}
// image 1 d'abord ; si elle n'existe pas, l'emplacement vide (avec le texte du plan) reste affiché
const first = new Image();
first.onload = () => { hasFrames = true; frames[0] = first; sizeCanvas();
  for (let i = 1; i < SEQ.count; i++) { const im = new Image(); im.onload = draw; im.src = SEQ.src(i); frames[i] = im; } };
first.src = SEQ.src(0);
addEventListener('resize', sizeCanvas);

const tl = gsap.timeline({ defaults: { ease: 'none' }, scrollTrigger: {
  trigger: '#scene', start: 'top top', end: () => '+=' + (reduce ? 520 : 720) + '%', pin: true, scrub: reduce ? true : .5 } });
tl.to(state, { p: 1, duration: 10, onUpdate: draw }, 0);   // les textes se placent sur la même timeline, en temps 0–10
```

## 2. Passage filmé (l'objet à l'écran devient la vidéo, puis plein écran)
Principe : à partir du temps 10 de la timeline, un canvas plein écran `#passage` dessine la vidéo de transition. Image 0 de la vidéo = objet posé exactement sur l'objet du DOM (`loaf`), puis l'échelle passe de « taille de l'objet » à « cover ».
```js
const PASS = { count: phone ? 61 : 121, src: i => `frames/passage/${phone ? 'mobile' : 'desktop'}/p_${String(i + 1).padStart(4, '0')}.webp` };
const VW = 1920, VH = 1080, OBJ = { x: 960, y: 450, w: 883 };   // l'objet dans l'image 0 (unités vidéo) — mesurer sur l'image de début
const pCanvas = document.getElementById('passage'), pCtx = pCanvas.getContext('2d');
const pFrames = [], pass = { p: 0, on: false };
function drawPassage() {
  if (!pass.on) return;
  const i = Math.min(PASS.count - 1, Math.round(pass.p * (PASS.count - 1)));
  let img = pFrames[i]; for (let k = i; (!img || !img.naturalWidth) && k >= 0; k--) img = pFrames[k];
  if (!img || !img.naturalWidth) return;
  const d = pCanvas.width / pCanvas.clientWidth, W = pCanvas.clientWidth, H = pCanvas.clientHeight;
  const L = loaf.getBoundingClientRect(), S = pCanvas.getBoundingClientRect();
  const k = gsap.parseEase('power2.inOut')(Math.min(1, pass.p / .4));          // 40 % du clip pour atteindre le plein écran
  const s = L.width / OBJ.w + (Math.max(W / VW, H / VH) - L.width / OBJ.w) * k;
  const ax = OBJ.x, ay = OBJ.y + (VH / 2 - OBJ.y) * k;
  const sx = (L.left + L.width / 2 - S.left) * (1 - k) + (W / 2) * k, sy = (L.top + L.height / 2 - S.top) * (1 - k) + (H / 2) * k;
  pCtx.setTransform(1, 0, 0, 1, 0, 0);
  pCtx.fillStyle = '#F2EBDF'; pCtx.fillRect(0, 0, pCanvas.width, pCanvas.height);  // couleur de fond de la page
  pCtx.setTransform(d * s, 0, 0, d * s, d * (sx - ax * s), d * (sy - ay * s));
  pCtx.drawImage(img, 0, 0, VW, VH);
}
if (!reduce) {
  tl.to('#final', { autoAlpha: 0, y: -20, duration: .5, ease: 'power2.in' }, 10)
    .to(pass, { p: 1, duration: 4, ease: 'none' }, 10);
  // Fondu enchaîné calculé depuis le temps de la timeline.
  // NE PAS utiliser fromTo(autoAlpha) avec immediateRender:false : en remontant vite, la vidéo restait affichée par-dessus le premier écran.
  let pA = -1;
  tl.eventCallback('onUpdate', () => {
    const a = gsap.utils.clamp(0, 1, (tl.time() - 10) / .45);
    pass.on = tl.time() >= 10;
    if (a !== pA) { pA = a;
      pCanvas.style.opacity = gsap.parseEase('power1.inOut')(a);
      pCanvas.style.visibility = a > 0 ? 'visible' : 'hidden';
      loaf.style.visibility = a < 1 ? 'visible' : 'hidden'; }
    drawPassage();
  });
}
```
Et allonger la scène (`end: '+=720%'` au lieu de 520 %). Sur téléphone, le « cover » d'une vidéo 16:9 montre le centre : c'est un gros plan, souvent très beau ; vérifier que l'objet reste dans le cadre.

## 3. Objet fixe qui voyage vers la section suivante (0 crédit)
- Une copie `position:fixed` de l'objet (img créée en JS, même `src` que la carte d'arrivée) prend la place exacte de l'objet à la fin du premier écran.
- Départ = boîte de l'objet ; arrivée = boîte de l'image dans la carte (calcul « contain »), recalculée en direct sur la fin (p 0,85 → 1) pour suivre la carte qui monte.
- Lissage : `gsap.to(rendu, { p, duration: .5, ease: 'power3.out', overwrite: true, onUpdate: poser })`.
- Même détourage et même `drop-shadow` CSS au départ et à l'arrivée : l'échange ne se voit pas.
- Déclarer les variables partagées avant usage (`let trajet = null`) : sinon erreur TDZ.

## 4. Autres transitions sans crédit
- Fond qui bascule crème → noir → crème : un calque `position:fixed; z-index:-1` dont l'opacité suit le scroll entre deux sections.
- Bandeau de mots géants épinglé (`pin`, `+=150%`), texte qui défile en x au scrub.
- Rideau en dôme (clip-path ellipse) qui monte, fenêtre en arche sur une photo.
- Chiffres qui tournent comme un compteur (prix), avec une copie `.vh` lisible par les lecteurs d'écran.

## 4 bis. Maquette sans vidéo, console propre (2026-11-18, projet transport)
- Mettre `count: 0` tant que la vidéo n'est pas découpée et ne rien charger dans ce cas : sinon la première image en 404 salit la console. Charger une séquence seulement à l'approche (`ScrollTrigger.create({ trigger, start: 'top bottom+=150%', once: true, onEnter: seq.charger })`).
- L'emplacement qui change de taille au scroll (objet → plein écran) : `fromTo` avec des valeurs **en fonctions** (`width: () => geo('hero').width`) + `invalidateOnRefresh: true`. Sur le **deuxième** `fromTo` du même élément, mettre `immediateRender: false`, sinon l'élément démarre directement dans le deuxième état.
- Changer la couleur de l'emplacement en route : tweener des variables CSS (`'--ph-bg'`, `'--ph-ink'`) sur l'élément.
- Menu en `dialog` + Lenis : on fait `lenis.stop()` à l'ouverture ; un lien du menu doit faire `lenis.start()` **avant** `lenis.scrollTo`, sinon le défilement est ignoré (l'événement `close` arrive trop tard).
- Ancre vers une section épinglée : viser son `.pin-spacer` parent, pas la section (qui est en `position:fixed` pendant l'épinglage).
- Brancher les clips d'une scène un par un : donner à la séquence un temps `fin` (`seq.p = Math.min(1, t / cfg.fin)`). Clip 1 seul → `fin: 6` sur une timeline de 12 ; il reste ensuite sur sa dernière image. Quand les clips suivants sont mis à la suite dans le même dossier, monter `fin`. `count: phone ? 61 : 121` (12 i/s téléphone, 24 i/s ordinateur).
- Vérifier le bord de l'image avec un `zoom` pleine résolution ou en lisant les pixels du canvas (`getImageData`) : la capture réduite en JPEG fait croire à un cadre qui n'existe pas.

## 5. Mouvement réduit
`reduce` → pas de Lenis, pas de passage filmé, fondus au lieu des déplacements, image fixe à la place des séquences.

## 6. Plan-séquence de N clips sur une seule timeline (2026-11-18, projet transport)
- Une seule section épinglée (+2600 %), une timeline de 66 unités, un tableau `CLIPS = [{ nom, debut, fin, n: [ordinateur, téléphone] }]`. Le clip actif est `CLIPS.find(c => t < c.fin)` ; l'image = `(t - debut) / (fin - debut)`. Un canvas plein écran « cover » pour tous les clips. Charger un clip quand `t >= debut - 6`.
- **Animatique calculée depuis le temps** (fonction `animatique(t)` qui pose les styles directement, pas de tweens) : juste en descendant ET en remontant, et masquée plan par plan dès que le clip correspondant a ses images.
- **Chocs en temps réel** : secousse (timeline gsap de 8 petits `x/y/rotation` décroissants sur un calque `.camera`) et flash (calque blanc, `opacity` f → 0 en 0,6 s), déclenchés quand le temps franchit un moment en descendant (`tAvant < k.t && t >= k.t`). Rien en mouvement réduit.
- **Jour → nuit** : tweener des variables CSS sur la section (`'--bg'`, `'--ink'`, `'--ink2'`, avec `immediateRender: false`) ; textes, voile et repères utilisent ces variables.
- **Zoom de vitesse** : `gsap.quickTo('#vue', 'scale')` alimenté par `lenis.on('scroll', e => zoom(1 + Math.min(Math.abs(e.velocity), 70) * .001))`.
- **Voile de lecture** = dégradé de la couleur de fond (`var(--bg)` → transparent) : marche de jour comme de nuit.
- Composer pour le texte : colonne de texte à gauche, interface à droite, l'action au centre (l'objet glisse à droite quand le texte arrive ; la route choisie au centre). Sur téléphone, SVG en `meet` avec un `viewBox` recadré sur l'action.
- Vérification : les captures prises juste après un `scrollTo` montrent l'état précédent (scrub + Lenis) ; attendre ~2 s ou vérifier `tCourant`.
- **Cadre `'haut'`** (2026-11-18, projet transport) : pour un rendu 3D sur fond uni, dessiner l'image entière, collée en haut, sans rognage ni agrandissement (`s = Math.min(film.width/w, film.height/h)`, `y = 0`) ; le fond du rendu continue la page. Rien n'est agrandi, donc rien n'est flou (règle 7).
- **Texte vs objet du rendu** : mesurer où commence l'objet dans l'image (ex. la pile au tiers) et limiter la colonne de texte de cette scène : `.say[data-s="1"]{max-width:calc(33vw - var(--g) - 1.5rem)}` sur ordinateur.

## Cadrage qui passe de « haut » à plein écran dans un clip (2026-11-18, projet transport)
Un clip qui suit un clip cadré « haut » (image entière collée en haut, fond de page dessous) doit commencer pareil, sinon saut. Champ `plein: p => 0..1` dans `CLIPS` (p = avancée dans le clip) : `s = sHaut + (sCover - sHaut) * k`, `y = k * (H - h) / 2`. Sur téléphone, `sHaut` = calé sur la largeur (comme la fin du clip précédent). Monter `k` pendant que la caméra avance : le zoom ne se voit pas. Retirer le voile de texte pendant un passage au blanc + bascule jour/nuit (sinon voile gris sale), le remettre avant le texte suivant.

## 7. Poids : AVIF à côté du WebP (2026-11-19, projet transport)
- Séquences à **routes fines et lumières de villes** (globe de nuit) : baisser la qualité WebP ne gagne presque rien. **AVIF** (`avifenc -q 38 -s 6 -j 8 in.png out.avif`) donne la même image pour ~40 % du poids WebP q74 ; temps de décodage comparable (21,6 ms contre 24,4 ms par image 1600 px).
- Réglage mesuré : ordinateur q38 (les petites lumières restent), téléphone q32 (écran plus petit, rien ne se voit). En dessous de q32 sur ordinateur, les lumières faibles disparaissent.
- Garder le WebP à côté pour les vieux navigateurs. Détection une fois au chargement, puis choix de l'extension par clip (`avif: true` dans `CLIPS`) :
  ```js
  let avifOk = false;
  { const t = new Image(); t.onload = () => { avifOk = t.naturalWidth > 0; }; t.src = 'data:image/avif;base64,…(AVIF 1×1)…'; }
  c.src = i => `frames/${c.nom}/${phone ? 'mobile' : 'desktop'}/f_${String(i + 1).padStart(4, '0')}.${c.avif && avifOk ? 'avif' : 'webp'}`;
  ```
- Installer : `brew install libavif` (avifenc / avifdec).

## 8. Le site sous l'histoire ne doit pas faire « IA » (2026-11-19, projet transport)
Après une histoire filmée très propre au client, le client a trouvé la partie « site normal » « trop IA ». Ce qui trahissait : même en-tête à chaque section (titre + ligne grise), 3 cartes à icône, étapes 1-2-3 en gros chiffres, frise à 3 points, boutons pilules partout, phrases en deux temps (« Vous décrivez, on cherche. »), le même principe répété 6 fois, flou utilisé pour cacher (lu comme un chargement), boutons qui ne mènent nulle part.
Première tentative, **rejetée** (2026-11-19) : prendre les objets du métier comme gabarits (bon de demande à cases, tampon, noms caviardés, plaques rectangulaires à 3 px en capitales). Le client l'a trouvée « encore plus style IA » : un « concept » imposé sans référence se lit lui aussi comme fabriqué.
Ce qui a marché (2026-11-20) : **demander 1 ou 2 sites que le client aime et les imiter**. Pour projet transport, deux sites propres et modernes : fond blanc, grandes photos arrondies (28 px), boutons pilules, titres en minuscules avec une deuxième moitié grise, accordéon à icônes, mosaïque photo + carte chiffre colorée, FAQ numérotée avec encart « une autre question ? », bannière photo, pied clair à colonnes. Photos = **images fixes tirées des clips déjà rendus** (0 crédit), ce qui garde le monde de l'histoire.
Leçon : avant de refaire un design jugé « trop IA », **demander des références d'abord** au lieu de proposer un concept. Garder de l'ancienne version : dire le principe une seule fois, une vraie destination à chaque bouton, un seul orange par écran, rien d'inventé sur les points métier non définis.
Pièges vus : un voile `::before` en position absolue passe **sous** une `<img>` absolue placée après lui (mettre `z-index:1` au voile, `2` au texte) ; un titre clair sur une photo de nuit éclairée reste illisible même voilé → photo en haut de la carte (64 %), fondu vers la couleur de fond, texte en bas sur fond uni ; pied de page clair = cases de formulaire blanches sur fond gris, sinon elles disparaissent.

## 9. Aimant entre les points de repos, avec Lenis (2026-11-24, projet biographie)
Demande client : « je ne veux pas que les gens scrollent trop ». Réponse : plan-séquence court (4 actes, ~6 écrans, timeline de 60 unités sur +600 %) + **aimant** : quand le visiteur s'arrête entre deux, la page glisse jusqu'au prochain point de repos (`REPOS = [9, 11.8, …]`, un par phrase lisible) + 4 repères de chapitres cliquables.
- Ne pas utiliser `snap` de ScrollTrigger avec Lenis (ils se battent). Faire l'aimant soi-même sur `lenis.on('scroll')` avec une minuterie.
- **Piège** : un `lenis.scrollTo` lancé trop tôt après un défilement natif (doigt, molette système) est annulé, car Lenis garde l'état « native » environ 400 ms. Attendre **450 ms** après le dernier événement, et ne jamais lancer si `lenis.isScrolling` est encore vrai (on réessaie toutes les 150 ms).
- `lenis.direction` vaut 0 à l'arrêt : garder le dernier sens non nul.
- Choix de la cible : le repos suivant dans le sens du défilement s'il est à moins de 4,5 unités, sinon le plus proche. Rien tout en haut quand on remonte (le nom reste tranquille).
- Pendant les vérifications, couper l'aimant (`window.__noAimant = true`), sinon il déplace la page entre deux captures. Si le panneau du navigateur est caché, les rAF sont ralentis et l'aimant ne peut pas être testé : le faire essayer à la main.

## 10. Ouverture « nom géant → image dans les lettres » sans vidéo (2026-11-24, projet biographie, d'après un site de référence)
Deux calques par-dessus le canvas : `#nomPlein` (lettres claires sur fond nuit, opaque) qui s'efface, puis `#nomMasque` (fond **noir**, lettres **blanches**, `mix-blend-mode: multiply`) : le noir cache tout, le blanc laisse voir le canvas. On l'agrandit (`scale` 1 → 3,4) et on l'efface : l'image prend tout l'écran. La section a besoin de `isolation:isolate`. Marche avec l'animatique comme avec la vraie vidéo.
Textes : en bas de l'écran (bottom 15vh) avec un voile en dégradé vers le haut, pour que l'objet du centre ne passe jamais sous le texte ; un bloc centré (chiffres) assombrit le canvas derrière lui.

## 11. Canvas étiré après un changement de taille (2026-11-24, projet biographie)
Symptôme : image « aplatie » quand la fenêtre change de forme sans rechargement (panneau redimensionné, émulation retirée) ; un rechargement corrige. Cause : le tampon du canvas garde l'ancienne taille, le CSS l'étire. Correction : `ResizeObserver` sur le canvas (recalcul + `ScrollTrigger.refresh()`) ET, au début de `rendu()`, si `clientWidth/clientHeight` ≠ `W/H`, recaler `film.width/height` avant le `setTransform(D…)`.

## 12. Plusieurs clips : chargement différé et texte qui évite l'objet (2026-11-24, projet biographie)
- `chargerClip(C)` lancé depuis `rendu()` quand `t` approche de la scène (ex. `if (t > 6) chargerClip(CLIP2)`), et `imageClip(C, p)` qui renvoie l'image chargée la plus proche. Tant que le clip n'est pas prêt, on garde l'aperçu photo (début → fin en fondu).
- Quand l'objet occupe le centre et le bas (des mains), la phrase va dans le coin vide (`.say.droite` : bas à droite, 31vw) sur ordinateur et reste centrée en bas sur téléphone.
- Piège de vérification : avec l'émulation téléphone, le panneau peut avoir `innerWidth` (483) ≠ `clientWidth` (375). Les éléments `position:fixed` « débordent », mais ce n'est pas un défaut du site. Comparer `scrollWidth` à `clientWidth` et regarder `visualViewport.scale`.
