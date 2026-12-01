---
name: site-scroll-video
description: Construit une landing page « motion design » photoréaliste pilotée au scroll pour un client (commerce, artisan, produit) — scénario d'abord, maquette avec emplacements vides, image clé validée, images de début et de fin, vidéo générée entre les deux (Higgsfield, ou rendu 3D local avec Blender si Higgsfield n'est pas disponible), découpage image par image, canvas scrubé au scroll (GSAP + ScrollTrigger + Lenis), transitions où un même objet voyage d'une scène à l'autre. Processus éprouvé sur plusieurs maquettes clients (boulangerie, transport, biographie). Utiliser dès que l'utilisateur veut une landing page avec vidéo au scroll, du scrub, une séquence d'images, un « site animé / motion design », une transition filmée entre deux sections, ou lance /site-scroll-video.
---

# Site scroll-vidéo

Si un projet précédent fait avec ce skill existe (`index.html` = version retenue, `DESIGN.md` = direction visuelle, `archives/` = version écartée), l'ouvrir et s'en inspirer avant de partir de zéro.

`K=~/.claude/skills/site-scroll-video` — scripts dans `$K/scripts`, détails dans `$K/references`.

L'utilisateur parle français : répondre en français simple, propositions courtes.

## L'idée en une phrase
Tout part d'un **scénario** : une histoire filmée que le visiteur fait avancer avec son doigt. Chaque scène est une vraie vidéo, et **un même objet passe d'une scène à l'autre** (la caméra recule, l'objet se pose ailleurs) : la transition, c'est l'animation. Le code ne dessine pas le mouvement, la vidéo le montre ; le code pose les textes par-dessus.

## 0. Avant tout : quel outil pour les images et les vidéos ?
Au début de chaque projet, **vérifier ce qui est disponible**, dans cet ordre, et le dire à l'utilisateur en une phrase :
1. **Higgsfield** (connecteur MCP) : chercher ses outils avec ToolSearch (`balance`, `generate_image`, `generate_video`). S'ils existent et que `balance` répond → méthode normale (images et vidéos générées, voir `references/generation.md`).
2. **Pas de Higgsfield** (outils absents, connecteur non relié ou solde à 0) → **regarder si c'est faisable avec Blender**, en local et gratuit :
   - Blender est-il installé ? `command -v blender || ls /Applications/Blender.app/Contents/MacOS/Blender` (Windows/Linux : `blender --version`). Noter la version.
   - S'il manque : proposer de l'installer (`brew install --cask blender` sur Mac, ~1,3 Go, ou blender.org), vérifier la place libre et **attendre l'accord** avant d'installer.
   - Puis **passer le scénario scène par scène** et classer chaque plan :
     - **Faisable en Blender** (bon résultat) : objets et produits aux formes simples ou mécaniques (boîte, bouteille, flacon, chaussure stylisée, conteneur, appareil), mouvements de caméra (orbite, recul, traversée), objet qui tourne, s'ouvre, se pose, tombe ; scènes « abstraites » (globe, mer, ciel, particules, lumières) ; style **3D studio** sur fond uni de la couleur de la page.
     - **Difficile ou peu crédible en Blender** : personnes, visages, mains, nourriture très réaliste (mie de pain, fruits), matières naturelles fines (tissus, végétaux qui poussent), photo « reportage ». Pour ces plans, proposer : les **photos/vidéos du client** (tournées au téléphone sur fond uni), un **autre générateur** que l'utilisateur possède, une **transition sans vidéo** (objet fixe qui voyage, rideau, couleur qui bascule, §9), ou un style 3D assumé au lieu du photoréalisme.
   - Présenter ce tableau (plan → Blender / autre solution) à l'utilisateur et **attendre son choix** avant de construire.
   - Méthode Blender détaillée (scripts `bpy`, caméra, fond = couleur de la page, rendu EEVEE, temps par image, pièges) : `references/generation.md`, parties « vraie 3D gratuite avec Blender » et « Vraie 3D locale ».
3. **Ni Higgsfield ni Blender possible** → maquette complète avec animatique (§3) et transitions sans vidéo (§9), et le dire clairement.

Avec Blender, les étapes 4 à 6 changent : l'image clé = un premier rendu de la scène (à valider), les images de début et de fin = des rendus de la même scène, et la « vidéo » = la séquence rendue image par image (même scène pour tous les clips : raccords parfaits). Pas de crédits, mais du temps de rendu : l'annoncer (ex. ~2–5 s par image en EEVEE sur un Mac M1, 120 images ≈ 5–10 min).

## Règles qui ne se discutent pas
1. **Crédits :** (avec Higgsfield ; avec Blender, remplacer « prix » par « temps de rendu ») aucune génération (image ou vidéo) avant que l'utilisateur ait validé la maquette avec des emplacements vides. Avant chaque génération : prix exact (préflight `get_cost: true`), ce qui sera produit, et attendre le « oui ». Toujours l'image la moins chère d'abord. Si le prix réel dépasse l'annonce, s'arrêter et redemander.
2. **Image clé avant vidéo :** jamais de vidéo sans image de départ ET image de fin validées.
3. **Réparer gratuitement d'abord :** un défaut d'image se corrige en local (détourage, recadrage, retouche) avant de proposer une nouvelle génération.
4. **Pas de look « IA » :** pas de serif fin + crème + mot en italique coloré, pas d'étincelles ✦, pas de couchers de soleil saturés ni d'objets qui flottent sans raison. Signes tirés du métier du client (ex. la grigne du boulanger). Quand le goût est incertain : 3–4 vraies options dans la page avec un sélecteur, et l'utilisateur choisit.
5. **« Un peu de X » = une petite touche.** Message dicté pas clair → une seule question courte, attendre.
6. **Comparer plutôt que deviner :** quand deux directions se valent, construire piste A et piste B dans deux fichiers, l'utilisateur compare dans le navigateur et garde la meilleure.
7. **L'objet n'est JAMAIS flou** (retour client, 2026-11-18) : le visiteur s'arrête n'importe où, chaque image doit être nette à l'arrêt. Une image floue = « on regarde une vidéo qu'on tourne », l'effet est cassé. Donc : (a) dans le prompt vidéo, toujours « no motion blur, every frame tack-sharp, crisp edges, slow controlled camera move » et pas de mouvement de caméra rapide ; (b) avant de découper, mesurer le flou de chaque image (`ffmpeg -i clip.mp4 -vf "crop=iw*.5:ih*.6:iw*.4:ih*.15,blurdetect=block_width=32:block_height=32,metadata=print:file=-" -f null - 2>&1 | grep -o "blur=[0-9.]*"` ; net ≈ 6–7,5, flou dès ~8,5) et retirer les images floues (coupe franche entre deux morceaux nets) ; (c) ne jamais agrandir une image : ordinateur à la largeur native de la vidéo (`LD=1920`), téléphone en recadrage portrait pleine hauteur (`MW=760`) avec `scripts/fond.zsh`. Le zoom de vitesse doit revenir à 1 à l'arrêt.

## Déroulé complet (checklist)
0. **Outil : Higgsfield ou Blender ?** → 1. Brief → 2. **Scénario** → 3. Maquette à emplacements vides → 4. Image clé → 5. Images de début et de fin → 6. Vidéo → 7. Découpage image par image → 8. Intégration au scroll → 9. Transitions entre scènes → 10. Vérification → 11. Livraison et sauvegarde → 12. **Enrichir ce skill** (voir plus bas).

### 1. Brief
Demander (court) : le client et ce qu'il vend, l'adresse/horaires/prix (sinon contenus fictifs signalés), 1 à 3 références visuelles (vidéo ou site qu'il aime), couleurs de marque. Écrire `PRODUCT.md` (qui, pour qui, ton) et commencer `DESIGN.md`.

### 2. Scénario (le cœur de tout)
Écrire le script vidéo de la page **avant** tout design, avec le modèle de `references/scenario.md` :
- une scène par section (premier écran, produits, atelier, infos, venir…) ;
- pour chaque scène : ce qu'on voit, le mouvement de caméra, **l'objet fil rouge** et où il entre/sort, le texte posé par le code ;
- pour chaque passage entre deux scènes : la dernière image de la scène N = la première de la scène N+1 (même cadrage, même objet, même place). C'est ce qui rend tout fluide.
Faire valider le scénario. Les plans s'affichent ensuite comme texte dans les emplacements vides de la maquette (tableau `PLANS`).

### 3. Maquette avec emplacements vides
Page complète en un seul `index.html` (HTML/CSS/JS, GSAP 3.12.5 + ScrollTrigger + Lenis 1.1.13). Les vidéos sont des emplacements vides qui affichent le plan en cours au scroll. Le scroll, les épinglages, les textes, le menu, le responsive marchent déjà. → Validation de l'utilisateur. Seulement alors on dépense.

### 4. Image clé
Une seule image photoréaliste de la scène 1 (style studio ou reportage, lumière naturelle, fond qui se fond dans la page). Prompts et modèles : `references/generation.md`. → Validation.

### 5. Images de début et de fin
À partir de l'image clé validée (en référence), produire l'image de **fin** de la scène (même lumière, même objet). L'image de **début** est souvent construite en local pour coller pile à ce qui est déjà à l'écran : `swift $K/scripts/depart.swift objet.png debut.png` (objet détouré posé sur la couleur de fond de la page, à la même taille/place). Proposer 2 fins si besoin, l'utilisateur choisit (« Essai 1 »).

### 6. Vidéo
Image de début + image de fin → un clip (5 ou 10 s, son coupé). Caméra fixe si c'est l'objet qui bouge ; recul de caméra pour une transition vers la scène suivante. Planche-contact pour vérifier avant de découper :
`ffmpeg -i clip.mp4 -vf "fps=2,scale=480:-2,tile=5x2" planche.jpg`.

### 7. Découpage image par image
`zsh $K/scripts/extraire.sh clip.mp4 frames/<nom>` → `desktop/` (24 i/s, 1600 px) et `mobile/` (12 i/s, 960 px) en WebP. Le script passe par PNG puis `cwebp` (marche même si ffmpeg n'a pas libwebp).
Objet à détourer (fond transparent, posé sur la page) : `swift $K/scripts/detoure-dossier.swift png/ png-detoures/` puis `cwebp -alpha_q 90`. Toujours contrôler le détourage sur fond noir ET sur le fond de la page : `swift $K/scripts/apercu.swift image.png apercu.jpg`. Une image fixe très propre : `swift $K/scripts/masque.swift in.png out.png 1.5` (le dernier chiffre resserre le bord, enlève le halo).

### 8. Intégration au scroll
Patrons de code prêts : `references/integration.md` (séquence dans un canvas, chargement progressif, scène épinglée, passage filmé qui part de l'objet à l'écran et finit en plein écran, fondu enchaîné fiable dans les deux sens, mouvement réduit).

### 9. Transitions entre scènes (ce qui fait « wow »)
Au choix, du moins cher au plus fort :
- **Objet fixe, page qui défile** : une copie fixe de l'objet prend sa place exacte puis glisse vers sa place suivante ; même image au départ et à l'arrivée (détourée pareil, même ombre) pour que l'échange ne se voie pas. 0 crédit.
- **Rideaux, dômes, couleurs qui basculent** (crème → noir → crème), bandeaux de mots géants épinglés, portes qui s'ouvrent. 0 crédit.
- **Passage filmé** (la piste retenue pour le projet boulangerie) : vidéo de transition entre la fin d'une scène et la suivante, première image calée au pixel sur l'objet à l'écran, puis l'image grandit jusqu'au plein écran. ~9 crédits.
Le fil rouge doit toujours rester lisible : l'œil ne cherche jamais où est passé l'objet, l'objet ne passe jamais sur un texte.

### 10. Vérification (dans le navigateur intégré)
Voir `references/verification.md`. En bref : ordinateur 1280×800 ET téléphone 375×812 ; descendre ET remonter ; pas de débordement horizontal (`scrollWidth === innerWidth`) ; console sans erreur ; image 0 de chaque vidéo pile sur l'élément qu'elle remplace ; `prefers-reduced-motion` respecté.

### 11. Livraison et sauvegarde
Mettre la version retenue en `index.html`, l'autre en `archives/` (chemins corrigés en `../`). Mettre à jour `DESIGN.md` (chaque choix + date). Garder les sources dans `visuels/`. Copier le tout dans le dossier projet de l'utilisateur, à côté et sans écraser l'existant. Les corrections d'`AUDIT.md` se font à la fin, quand l'utilisateur le demande.

## Enrichir ce skill à chaque utilisation (obligatoire)
Ce skill doit s'améliorer à chaque projet. Pendant le travail, dès qu'une méthode, une astuce, un réglage, un prompt, un piège ou une transition marche bien (ou au contraire échoue), l'ajouter ici **avant la fin de la session** :
- **Où l'écrire :** dans la bonne fiche (`references/scenario.md`, `generation.md`, `integration.md`, `verification.md`), ou dans ce fichier si c'est une règle générale. Un script réutilisable va dans `scripts/` avec une ligne d'usage en commentaire.
- **Quoi écrire :** ce qui a marché, pourquoi, et comment le refaire (code, prompt, prix constaté, réglage exact). Pour un échec : le symptôme et la correction.
- **Comment :** court, concret, en français simple, daté (ex. « 2026-12-03, projet Café X »). Ajouter à la liste « Journal des trouvailles » ci-dessous une ligne qui pointe vers l'ajout.
- **Ne pas** recopier des détails propres à un seul client (adresse, prix du client) ; garder ce qui sert au prochain site.
- Si une nouvelle info contredit une ancienne, corriger l'ancienne au lieu d'empiler.
- En fin de session, dire à l'utilisateur en une phrase ce qui a été ajouté au skill.

### Journal des trouvailles
- 2026-11-24, projet biographie : mains réalistes = Nano Banana 2.1 en cadrage serré, puis Kling entre début et fin (8,75 crédits, net) ; chargement différé des clips et texte dans le coin vide → `references/generation.md` (fin) et `references/integration.md` §12.
- 2026-11-24, projet biographie : demander l'apparence d'une personne réelle avant toute image (mains comprises) ; `_min.webp` du CDN en pleine résolution → `references/generation.md` (fin).
- 2026-11-24, projet biographie : image aplatie après changement de taille de fenêtre → recalage du canvas (`ResizeObserver` + contrôle dans `rendu`) → `references/integration.md` §11.
- 2026-11-24, projet biographie : clip germination (nature lente, caméra fixe) net du premier coup à 8,75 crédits ; découpe téléphone en 1280 px avec la bande nette → `references/generation.md` (fin).
- 2026-11-24, projet biographie : avant la maquette, ouvrir les sites de référence dans le navigateur, relever polices et couleurs en JS (`getComputedStyle`), garder les captures dans `references/` et faire une planche « ce qu'on prend à chaque site » ; aimant Lenis (piège des 400 ms) et ouverture « image dans les lettres » → `references/integration.md` §9–10.
- 2026-11-20, projet transport : refonte « papiers du fret » rejetée ; demander des sites de référence au client et les imiter, photos tirées des clips rendus → `references/integration.md` §8.
- 2026-11-18, projet boulangerie : fondu enchaîné du passage filmé calculé depuis `tl.time()` plutôt qu'avec `fromTo(autoAlpha)` (qui restait affiché en remontant) → `references/integration.md` §2.
- 2026-11-19, projet transport : globe de nuit, mer Ocean + écume Shrinkwrap, changement d'échelle par réduction au centre, piège texture magenta → `references/generation.md` (Vraie 3D locale).
- 2026-11-19, projet transport : fondu rond centré sur l'objet suivi, cible de plongée propre au téléphone → `references/generation.md` ; capture floue du panneau caché, voile téléphone trop haut, texte qui sort avant le plan large → `references/verification.md` (Pièges vus en vérifiant).
- 2026-11-18, projet transport (plateforme B2B, pas de produit physique) : choisir l'objet universel du métier comme fil rouge et montrer les règles métier dans les cartes → `references/scenario.md` ; maquette sans 404, emplacement qui grandit en plein écran, piège Lenis + menu `dialog` → `references/integration.md` §4 bis.
- 2026-11-18, projet transport : direction 3D studio (demander photo ou 3D avant l'image clé) ; réglages Kling 3.0 et dérive du fond pendant la vidéo, corrigée par `scripts/fond.zsh` → `references/generation.md` « Trouvailles » ; brancher les clips un par un avec `fin` → `references/integration.md` §4 bis.
- 2026-11-18, projet transport : script v1 « objet qui tourne » rejeté (« trop basique ») → recette « expérience » (impact, traversée, monde, geste fort, planète) + animatique dans la maquette → `references/scenario.md` §7 ; plan-séquence de N clips, chocs, jour/nuit, zoom de vitesse → `references/integration.md` §6.
- 2026-11-18, projet transport : clip « impact » (fond vide → objet posé, Kling invente chute + poussière + orbite) et `fond.zsh` v2 (médiane, mode `haut`) → `references/generation.md` ; texte décalé après l'orbite pour que l'objet ne passe jamais dessus.
- 2026-11-18, projet transport : client choqué par l'objet flou à l'arrêt (flou de bouger de Kling pendant la chute et l'orbite + images téléphone agrandies ×2,7) → règle 7 « jamais flou » ci-dessus, mesure `blurdetect`, `fond.zsh` options `LD` / `MW` / `MX` / `DEPART`.
- 2026-11-18, projet transport : clip « traversée » en vraie 3D dans la même scène Blender (raccord parfait), caméra téléphone portrait séparée, ombres, poids → `references/generation.md` ; cadrage `plein` haut → plein écran et voile retiré au passage au blanc → `references/integration.md` (fin).
- 2026-11-18, projet transport : script « Le chargement » inspiré d'une référence du client (vrais gestes du métier, caméra calme) ; animatique sans objet qui surgit → `references/scenario.md` (fin).
- 2026-11-18, projet transport : palonnier qui lâche trop tôt réparé par `scripts/accroche.py` → `references/generation.md` ; cadre `'haut'` et colonne de texte limitée → `references/integration.md` §6.
- 2026-11-18, projet transport : image de fin construite en local (`scripts/pose.py`), verrous recalés (`scripts/verrous.py`), liste de contrôle avant de montrer une image → `references/generation.md`.
- 2026-11-19, projet transport : séquences lourdes (globe de nuit) → AVIF à côté du WebP, ~40 % du poids, détection `avifOk` → `references/integration.md` §7.
- 2026-11-19, projet transport : la partie « site » sous l'histoire jugée « trop IA » → inventaire des tics et recette « objets du métier + plaques + un seul orange » → `references/integration.md` §8.

## Faire encore mieux que la première maquette
- **Penser la chaîne dès le scénario** : générer les scènes à la suite, la dernière image de chaque clip servant d'image de début au suivant. Le site devient un seul plan-séquence.
- **Un seul monde visuel** : même plateau, même lumière, même focale pour toutes les générations (passer l'image clé en référence à chaque fois).
- **Poids** : viser < 8 Mo par séquence ordinateur et < 2 Mo téléphone ; ne charger une séquence que quand on approche de sa section.
- **Texte qui suit l'image** : les titres apparaissent quand l'objet se pose, pas avant ; vérifier que le titre n'a pas quitté l'écran quand il se révèle (téléphone surtout).
- **Image fixe de secours** pour le mouvement réduit et pendant le chargement.
