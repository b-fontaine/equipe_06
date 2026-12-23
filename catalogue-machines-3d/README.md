# Catalogue 3D des machines

Site de 65 machines de production (M-01 à M-65) : modèle 3D animé, fiche technique, aide au choix et fichier STEP (format 3D pour la CAO) à télécharger. Les noms et numéros affichés sur les machines sont inventés.

## Contenu

| Fichier ou dossier | Rôle |
|---|---|
| `index.html` | La page entière (mise en page et code) |
| `machines.js` | Chargement et animation des machines, aussi copié dans `web/ligne4-3d/` pour le tableau de bord |
| `data.json` | Textes, critères et animations des machines |
| `models/` | 65 modèles 3D |
| `textures/` | 195 images : couleur, matière (`orm`) et relief de chaque machine |
| `thumbs/` | 65 vignettes |
| `step/` | 65 fichiers STEP, enregistrés en `.step.txt` et renommés `.step` au téléchargement |
| `vendor/` | Bibliothèques et police embarquées, avec leurs licences |

## Intégrer à un projet

Dans ce dépôt, le catalogue reste hors de `web/` : il n'est pas publié avec le site.

Copier ce dossier **en entier**. Les chemins sont relatifs : il marche à la racine ou dans un sous-dossier. Il n'y a rien à compiler.

- **Site simple ou GitHub Pages** : poser le dossier où on veut, puis ouvrir `catalogue-machines-3d/`.
- **React, Vite, Next.js** : le mettre dans `public/`, puis faire un lien vers `/catalogue-machines-3d/index.html`.
- **Flutter web** : le mettre dans `web/`, puis faire un lien vers `catalogue-machines-3d/index.html`.

## Voir le site sur son PC

Un double-clic sur `index.html` ne suffit pas : le navigateur bloque la lecture des modèles. Il faut un petit serveur local, lancé depuis ce dossier :

```
python -m http.server 8000
```

Puis ouvrir http://localhost:8000

## À savoir

- Rien n'est chargé depuis un autre site : three.js 0.147.0 (3D), JSZip 3.10.1 (archive .zip) et la police Archivo sont dans `vendor/`.
- Seul le lien « Voir des photos réelles » ouvre un autre site (Google Images), au clic.
- Licences et origine des fichiers : voir « Crédits des ressources » dans le README du dépôt.
