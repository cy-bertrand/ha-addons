# Dépôt d'apps Home Assistant

[![Ajouter ce dépôt à Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fcy-bertrand%2Fha-addons)

[![Lint](https://github.com/cy-bertrand/ha-addons/actions/workflows/lint.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/lint.yml)
[![Mise à jour auto](https://github.com/cy-bertrand/ha-addons/actions/workflows/auto-update.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/auto-update.yml)

Ce dépôt fournit des **apps** (anciennement appelées « add-ons ») pour **Home Assistant OS**.

## Apps disponibles

| App | Description | Architectures |
|-----|-------------|---------------|
| [Open WebUI](open-webui/DOCS.md) | Interface Web d'IA auto-hébergée, à utiliser avec OpenRouter, derrière un reverse proxy comme NPMplus. | `amd64`, `aarch64` |

## Installation

### Méthode rapide

Cliquez sur le bouton **Ajouter ce dépôt à Home Assistant** ci-dessus, puis confirmez dans Home Assistant.

### Méthode manuelle

1. Ouvrez **Paramètres > Apps > Boutique d'apps**.
2. Menu **⋮ > Dépôts**.
3. Collez l'adresse : `https://github.com/cy-bertrand/ha-addons`
4. Cliquez sur **Ajouter**, puis fermez la fenêtre.
5. Actualisez la boutique (**⋮ > Rechercher des mises à jour**) et ouvrez **Open WebUI**.
6. Cliquez sur **Installer**, puis **Démarrer**.

> Le premier téléchargement prend plusieurs minutes (image de quelques Go).

## Premier démarrage

Ouvrez `http://IP_DE_HOME_ASSISTANT:8080` et **créez immédiatement votre compte** : le premier compte créé devient administrateur.

Détails (OpenRouter, NPMplus, sauvegardes) : voir la [documentation de l'app](open-webui/DOCS.md).

## Mises à jour automatiques

Un robot GitHub Actions vérifie **chaque lundi** la dernière version stable d'Open WebUI. S'il en trouve une nouvelle, il ouvre une **Pull Request** : vous restez maître de la fusionner ou non. Une fois fusionnée, Home Assistant propose la mise à jour dans **Paramètres > Apps**.

Vous pouvez aussi le lancer à la main : onglet **Actions > Update Open WebUI > Run workflow**.

## Structure du dépôt

```
repository.yaml           # Description du dépôt
open-webui/
  config.yaml             # Configuration de l'app
  DOCS.md                 # Documentation (onglet Documentation)
  CHANGELOG.md            # Journal des modifications
  translations/           # Textes de l'interface (fr, en)
  icon.svg, logo.svg      # Sources des images (voir ci-dessous)
.github/workflows/
  auto-update.yml         # Robot de mise à jour hebdomadaire
  lint.yml                # Vérification de la configuration
```

## Icône et logo

Home Assistant affiche `icon.png` (128x128) et `logo.png` (250x100 environ) placés dans le dossier `open-webui/`. Les sources `icon.svg` et `logo.svg` sont fournies ; voir `open-webui/IMAGES.md` pour la conversion en PNG.

## Licence

Ce dépôt (fichiers de configuration) est sous licence MIT. **Open WebUI** est un projet distinct, soumis à [sa propre licence](https://docs.openwebui.com/license) ; son nom et son logo appartiennent à ses auteurs.
