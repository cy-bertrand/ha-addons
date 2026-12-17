# Icône et logo de l'app

Home Assistant n'accepte que le format **PNG** : un SVG n'est pas affiché dans la boutique.

| Fichier | Taille | Où l'afficher |
|---------|--------|---------------|
| `open-terminal/icon.png` | 128 x 128 px | Liste des apps, vignette |
| `open-terminal/logo.png` | 250 x 100 px | Page de l'app |

## Génération automatique

Les fichiers `icon.svg` et `logo.svg` sont les sources. Le workflow **Images**
(`.github/workflows/images.yml`) convertit le SVG en PNG dès qu'un PNG est
absent : il suffit de modifier un SVG et de pousser sur `main`.

Après la création des PNG, rafraîchir la boutique d'apps dans Home Assistant
(*⋮ > Rechercher des mises à jour*) : l'icône apparaît en quelques minutes.

## Génération manuelle

1. Ouvrez `icon.svg` / `logo.svg` dans un convertisseur en ligne (svgtopng.com)
   ou dans Inkscape.
2. Exportez en PNG aux tailles ci-dessus.
3. Pour forcer une régénération : supprimez le PNG dans le dépôt, le workflow le
   recrée au prochain passage ; ou lancez **Actions > Images > Run workflow**.
