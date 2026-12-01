# Modèle de scénario

Écrire ce document avant tout design, le faire valider, puis le garder dans `DESIGN.md`.

## 1. L'histoire en une phrase
> Ex. boulangerie : « Le pain sort du four, s'ouvre, puis la caméra recule et on découvre le comptoir où il vous attend. »

## 2. L'objet fil rouge
L'objet que l'œil suit du début à la fin (le pain, une tasse, une chaussure, une clé…). Il doit :
- être photographiable seul sur un fond uni (pour le détourage) ;
- pouvoir changer d'état en route (entier → ouvert → posé sur la planche) ;
- ne jamais passer sur un texte.

### Client sans produit physique (service, plateforme, B2B) — 2026-11-18, projet transport
- Prendre **l'objet le plus universel du métier** comme fil rouge (transport → un conteneur), pas un symbole abstrait (réseau lumineux, globe : look « IA »).
- Une scène par étape du parcours utilisateur (besoin → recherche → décision → résultat → appel final) : la page raconte le service en le montrant.
- Les **règles métier** se montrent dans l'image ou les cartes posées par le code (ex. identités floutées, une main humaine qui décide), pas seulement dans le texte.
- Deux scènes épinglées suffisent : une « objet sur le fond de la page » (claire), une « plein écran » (sombre) ; le passage entre les deux = l'emplacement qui grandit jusqu'au plein écran.

## 3. Les scènes (une par section)

| # | Section | Ce qu'on voit | Caméra | Objet : entre / sort | Texte posé par le code | Durée de scroll |
|---|---|---|---|---|---|---|
| 1 | Premier écran | Pain entier sur fond crème, il tourne puis s'ouvre en deux | fixe | centre / reste au centre | « Il sort du four à 6 h 30. » | +720 % |
| 2 | Passage | Les moitiés flottent, la caméra recule, elles se posent sur une planche au comptoir | recul | centre / sur la planche | — | (dans la même scène) |
| 3 | Les pains | 3 cartes produits | — | se pose dans la 1re carte | « Trois pains, cuits cette nuit. » | — |
| … | | | | | | |

## 4. Les passages (la règle d'or)
Pour chaque passage N → N+1, écrire :
- **dernière image de N** : cadrage, place et taille de l'objet à l'écran ;
- **première image de N+1** : identique ;
- **comment on passe** : objet fixe + page qui défile / rideau ou couleur / passage filmé (voir SKILL.md §9).

## 5. Les plans affichés dans la maquette
Recopier les plans dans le tableau `PLANS` de la page : ils s'affichent dans les emplacements vides tant que la vidéo n'existe pas, ce qui permet de valider le rythme du scroll sans dépenser un crédit.

```js
const PLANS = [
  [0,   'Plan 1 · Le pain entier, posé sur fond clair, tourne lentement.'],
  [.42, 'Plan 2 · Deux mains ouvrent le pain en deux. La mie apparaît.'],
  [.86, 'Plan 3 · Les deux moitiés, de face.']
];
```

## 6. Ce que ça coûte
Lister chaque génération prévue avec son prix préflight, et le total. L'utilisateur valide le total avant la première génération.

## 7. Viser le « wow » dès le premier script (2026-11-18, projet transport)
Échec : un premier scénario « objet en studio qui tourne, portes qui s'ouvrent » a été validé trop vite par le client, puis rejeté après le premier clip (« trop basique, juste un conteneur qui tourne, je veux du punch, un environnement 3D »). 14,75 crédits perdus.
- **Avant de valider, raconter le script en images de mouvement**, pas en plans fixes : le client valide souvent sans lire. Demander : « tu veux une vitrine produit (calme, élégant) ou une expérience (ça cogne, on voyage) ? ».
- **Recette « expérience »** qui a plu : un seul plan-séquence où la caméra ne s'arrête jamais ; l'objet entre avec un **impact** (tombe du ciel, s'écrase entre les lettres du logo) ; la caméra **traverse** l'objet (tunnel) ; **sortie sur un monde** (changement d'échelle, jour → nuit) ; un **geste fort** pour la règle métier (tampon qui frappe) ; travelling rapide ; final en **montée jusqu'à la planète**.
- Effets codés qui donnent le punch à 0 crédit : secousse de l'écran, flash, bascule jour → nuit de toute la page, zoom selon la vitesse de défilement, lettres du logo projetées. Voir `integration.md` §6.
- **Animatique** : dans la maquette, remplacer les emplacements vides par des repères dessinés qui bougent (objet qui tombe, cadres de tunnel, lumières, routes, lignes de vitesse, globe). Le client « voit » le film avant de payer.

- 2026-11-18, projet transport : **dans l'animatique, ne jamais faire « apparaître » un objet** (le client a vu des portes surgir au milieu et a cru que la vidéo ferait pareil). La caméra suit toujours le même objet fil rouge ; pour un tour de caméra en 2D, tasser le flanc et faire naître la face voisine à côté, et **effacer** les éléments secondaires (camion, roues) au lieu de les écraser, sinon l'effet « dessin animé » inquiète le client. Dire clairement que l'animatique est un croquis et que la vidéo sera en vraie 3D, avec perspective.
