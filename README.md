# site-scroll-video — skill Claude Code

Un skill pour Claude Code qui construit une landing page « motion design » pilotée au scroll : une histoire filmée que le visiteur fait avancer avec son doigt, où un même objet voyage d'une scène à l'autre.

Méthode : scénario → maquette à emplacements vides → image clé → images de début et de fin → vidéo générée entre les deux → découpage image par image → canvas scrubé au scroll (GSAP + ScrollTrigger + Lenis) → vérification.

## Installation
```bash
git clone https://github.com/MiessanEmmanuel/site-scroll-video.git ~/.claude/skills/site-scroll-video
```
Ou copier le dossier `site-scroll-video/` dans `~/.claude/skills/` (ou dans `.claude/skills/` d'un projet). Puis demander à Claude « fais-moi une landing page avec vidéo au scroll » ou taper `/site-scroll-video`.

## Prérequis
- **Génération d'images et de vidéos** : le skill est écrit pour le connecteur MCP **Higgsfield** (modèles `gpt_image_2_6`, `nano_banana_2_1`, `kling3_0`…). Les crédits sont payants : le skill annonce toujours le prix et attend ton accord avant chaque génération. Les prix notés datent de novembre 2026, à revérifier.
- **ffmpeg** et **cwebp** (`brew install ffmpeg webp`), **avifenc** en option (`brew install libavif`).
- **macOS** pour les scripts Swift (détourage avec Vision : `detoure-dossier.swift`, `masque.swift`, `apercu.swift`, `depart.swift`).
- **Python 3 + numpy** pour les scripts de retouche image par image (`anime.py`, `pose.py`, `accroche.py`, `verrous.py`).
- **Pas de Higgsfield ?** Le skill vérifie au début s'il est disponible. Sinon, il regarde si **Blender** est installé (ou propose de l'installer) et classe chaque plan du scénario : faisable en 3D locale gratuite (produits, objets, mouvements de caméra, scènes abstraites) ou à faire autrement (tes propres photos/vidéos, un autre générateur, une transition sans vidéo).

## Contenu
- `SKILL.md` : la méthode complète, les règles et le journal des trouvailles.
- `references/` : `scenario.md` (modèle de scénario), `generation.md` (prompts, modèles, prix, pièges), `integration.md` (patrons de code au scroll), `verification.md` (liste de contrôle).
- `scripts/` : outils de découpage, détourage et retouche. Chaque script indique son usage en première ligne. Les réglages en pixels de `accroche.py`, `anime.py`, `pose.py` et `verrous.py` viennent d'un clip précis : ce sont des exemples à adapter à ton image.

Le skill est rédigé en français.
