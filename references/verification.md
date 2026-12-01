# Vérifier (navigateur intégré)

Serveur de dev : `.claude/launch.json` + `preview_start`. Recharger avec `?v=xx` pour casser le cache.

## Aller à un instant précis de la timeline
```js
window.allerA = async (t) => {
  const st = ScrollTrigger.getAll().find(s => s.trigger && s.trigger.id === 'scene');
  const y = st.start + (st.end - st.start) * t / st.animation.duration();
  if (window.lenis) lenis.scrollTo(y, { immediate: true, force: true });
  window.scrollTo(0, y); ScrollTrigger.update();
  await new Promise(r => setTimeout(r, 2500));          // le scrub lisse : attendre qu'il rattrape
  return st.animation.time().toFixed(2);
};
```
Pièges connus :
- Si le panneau est caché, `requestAnimationFrame` s'arrête : avancer à la main avec `for (…) { gsap.ticker.tick(); await sleep(30) }`.
- Les captures d'écran sont parfois en retard ou figées : attendre et recapturer, ou lire les pixels du canvas (`ctx.getImageData`) / reconstituer l'image avec ffmpeg (`scale=-2:812,crop=375:812` pour un téléphone en « cover »).
- Sur téléphone émulé, `lenis.scrollTo` peut ne pas suffire : ajouter `window.scrollTo`.

## Liste à cocher
- [ ] Ordinateur 1280×800 et téléphone 375×812 (`resize_window`), puis remettre `desktop`.
- [ ] Juste avant / juste après chaque passage : l'objet ne saute pas (taille, place, couleur du fond identiques).
- [ ] Descendre PUIS remonter : rien ne reste affiché par erreur.
- [ ] Les titres se révèlent quand ils sont à l'écran (téléphone surtout).
- [ ] `document.documentElement.scrollWidth === innerWidth` (pas de débordement).
- [ ] Console sans erreur ; aucune ressource en 404 (`performance.getEntriesByType('resource')`).
- [ ] Détourages vérifiés sur noir et sur crème.
- [ ] `node --check` du script : `awk '/<script>/{f=1;next}/<\/script>/{f=0}f' index.html > check.js; node --check check.js`.

## Pièges vus en vérifiant (2026-11-19, projet transport)
- **Capture floue ≠ image floue** : quand le panneau du navigateur est caché, les captures peuvent être floues ou « doublées ». Avant de refaire un rendu, comparer la netteté du canvas à celle de l'image source : `getImageData` sur une zone, moyenne des écarts entre pixels voisins, même calcul en Python sur le WebP (projet transport : 4,02 contre 4,03 → identiques, rien à refaire).
- **Voile de lisibilité trop haut sur téléphone** : un dégradé qui monte jusqu'à 62 % de l'écran éteint tout ce qui est en bas (globe, route orange). Le caler juste derrière le texte (mesurer le haut de chaque bloc texte avec `getBoundingClientRect`) et baisser sa force (variable CSS `--vf` animée par la timeline) dans les scènes où l'objet passe sous le texte.
- **L'objet ne passe jamais sous un texte** : vérifier aussi la fin de chaque clip ; si le plan final remplit le cadre (navire de trois quarts), faire sortir texte et carte avant, plutôt que de refaire le rendu.

