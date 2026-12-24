# Dépôt d'apps Home Assistant

[![Ajouter ce dépôt à Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fcy-bertrand%2Fha-addons)

[![Lint](https://github.com/cy-bertrand/ha-addons/actions/workflows/lint.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/lint.yml)
[![Mise à jour auto](https://github.com/cy-bertrand/ha-addons/actions/workflows/auto-update.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/auto-update.yml)
[![Release](https://github.com/cy-bertrand/ha-addons/actions/workflows/release.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/release.yml)

Ce dépôt fournit des **apps** (anciennement appelées « add-ons ») pour **Home Assistant OS**.

## Apps disponibles

| App | Description | Architectures |
|-----|-------------|---------------|
| [Open WebUI](open-webui/DOCS.md) | Interface Web d'IA auto-hébergée, à utiliser avec OpenRouter, derrière un reverse proxy comme NPMplus. | `amd64`, `aarch64` |
| [Open Terminal](open-terminal/DOCS.md) | Terminal et espace de travail pour agents IA, à brancher sur Open WebUI. **Isolé de Home Assistant par défaut** ; accès à HA uniquement à la demande, via un jeton d'accès longue durée. | `amd64`, `aarch64` |
| [Vaultwarden](vaultwarden/DOCS.md) | Gestionnaire de mots de passe open-source compatible Bitwarden (serveur léger en Rust). | `amd64`, `aarch64` |
| [NPMplus](npmplus/DOCS.md) | Reverse proxy nginx avec interface web : HTTP/3, Let's Encrypt, bouncer CrowdSec, WAF AppSec, filtrage par pays. | `amd64`, `aarch64` |

## Installation

### Méthode rapide

Cliquez sur le bouton **Ajouter ce dépôt à Home Assistant** ci-dessus, puis confirmez dans Home Assistant.

### Méthode manuelle

1. Ouvrez **Paramètres > Apps > Boutique d'apps**.
2. Menu **⋮ > Dépôts**.
3. Collez l'adresse : `https://github.com/cy-bertrand/ha-addons`
4. Cliquez sur **Ajouter**, puis fermez la fenêtre.
5. Actualisez la boutique (**⋮ > Rechercher des mises à jour**) et ouvrez l'app voulue.
6. Cliquez sur **Installer**, puis **Démarrer**.

> Le premier téléchargement prend plusieurs minutes (image de quelques Go).

## Premier démarrage

- **Open WebUI** : ouvrez `http://IP_DE_HOME_ASSISTANT:8080` et **créez immédiatement votre compte** ; le premier compte créé devient administrateur.
- **Open Terminal** : récupérez la clé d'API dans l'onglet **Journal**, puis branchez-la dans Open WebUI (URL `http://b4a4e55c-open-terminal:8000`).
- **Vaultwarden** : ouvrez `https://IP_DE_HOME_ASSISTANT:7277` (ou `http://` si SSL est désactivé) ; le jeton d'administration temporaire est affiché dans l'onglet **Journal** lors du premier démarrage.
- **NPMplus** : ouvrez `https://IP_DE_HOME_ASSISTANT:81` (certificat auto-signé) ; le mot de passe administrateur est celui de l'option `initial_admin_password`, ou celui généré au premier démarrage et affiché dans l'onglet **Journal**.

Détails : [Open WebUI](open-webui/DOCS.md) · [Open Terminal](open-terminal/DOCS.md) · [Vaultwarden](vaultwarden/DOCS.md) · [NPMplus](npmplus/DOCS.md).

## Mises à jour automatiques

Chaque lundi :
- trois robots GitHub Actions vérifient la dernière version stable d'Open WebUI, d'Open Terminal et de NPMplus ;
- **Renovate** (`renovate.json`) vérifie les mises à jour de Vaultwarden ainsi que des images de base et dépendances associées.

S'ils trouvent une nouvelle version, ils ouvrent une **Pull Request**. Une fois fusionnée, Home Assistant propose la mise à jour dans **Paramètres > Apps**.

Il est également possible de lancer le workflow GitHub Actions à la main : onglet **Actions > Update apps > Run workflow**.

Pour **NPMplus**, un second robot hebdomadaire (`watch-npmplus-upstream.yml`) surveille aussi le dépôt de l'app d'origine (LuckyTriple7/HA-AddOns) : s'il y a du nouveau dans les scripts ou les options, il ouvre une **issue** pour examen. Les changements de version de NPMplus sont gérés par le robot de mise à jour.

**Dependabot** met à jour les versions des actions GitHub utilisées dans les workflows : voir `.github/dependabot.yml`.

## Releases et tags

À chaque fusion sur `main` qui modifie la version d'une app, le workflow **Release** crée le tag correspondant (`open-terminal-v0.19.3`, `open-webui-v0.14.0`, `vaultwarden-v1.37.5`) et une **GitHub Release** dont les notes sont extraites du `CHANGELOG.md` de l'app. Une version déjà publiée n'est jamais taguée deux fois : si le tag existe, le workflow s'arrête.

Ces releases sont une trace lisible - (historique, notifications, abonnements RSS) ; la mise à jour proposée dans Home Assistant, elle, reste pilotée par le champ `version` du `config.yaml`.

## Qualité du code

À chaque *push* et *pull request*, le workflow **Lint** vérifie :

- la conformité des `config.yaml` au schéma des apps Home Assistant (`frenck/action-addon-linter`), pour chaque app ;
- les scripts shell avec **ShellCheck** (`open-terminal/run.sh`, `npmplus/run.sh`, `npmplus/selftest.sh`).

## Structure du dépôt

```
repository.yaml           # Description du dépôt
renovate.json             # Configuration Renovate (mises à jour hebdomadaires)
open-webui/
  config.yaml             # Configuration de l'app
  DOCS.md                 # Documentation (onglet Documentation)
  CHANGELOG.md            # Journal des modifications
  translations/           # Textes de l'interface (fr, en)
  icon.svg, logo.svg      # Sources des images (voir ci-dessous)
open-terminal/
  config.yaml             # Configuration de l'app (options, ports, map)
  Dockerfile              # Étend l'image officielle Open Terminal (tag épinglé)
  run.sh                  # Point d'entrée : options -> environnement, accès HA à la demande
  DOCS.md
  CHANGELOG.md
  translations/
  icon.svg
npmplus/
  config.yaml             # Configuration de l'app (options, ports, map)
  Dockerfile              # Image NPMplus épinglée + point d'entrée de l'app
  run.sh                  # Point d'entrée (options, journaux, CrowdSec, anti-usurpation d'IP)
  selftest.sh             # Auto-test de l'app
  DOCS.md
  CHANGELOG.md
  translations/           # Textes de l'interface (fr, en)
  icon.png, logo.png      # Images (issues du projet NPMplus)
vaultwarden/
  config.yaml             # Configuration de l'app
  Dockerfile              # Build multi-étapes (Vaultwarden + interface web)
  DOCS.md                 # Documentation
  CHANGELOG.md            # Journal des modifications
  rootfs/                 # Scripts s6-overlay et configuration NGINX
.github/
  dependabot.yml          # Mises à jour des actions GitHub
  workflows/
    auto-update.yml       # Robot de mise à jour hebdomadaire (Open WebUI & Open Terminal)
    update-npmplus.yml    # Robot de mise à jour hebdomadaire de NPMplus
    watch-npmplus-upstream.yml  # Veille hebdomadaire du dépôt amont de NPMplus
    lint.yml              # Vérification de la configuration et des scripts
    release.yml           # Tag + GitHub Release à chaque nouvelle version
```

## Icône et logo

Home Assistant affiche `icon.png` (128x128) et `logo.png` (250x100 environ) placés dans le dossier de l'app. Les sources `icon.svg` et `logo.svg` sont fournies ; voir `open-webui/IMAGES.md` et `open-terminal/IMAGES.md` pour la conversion en PNG.

## Licence

Ce dépôt (fichiers de configuration) est sous licence MIT. **Open WebUI**, **Open Terminal**, **Vaultwarden** et **NPMplus** sont des projets distincts, soumis à leur propre licence ; leurs noms et logos appartiennent à leurs auteurs. Voir `npmplus/LICENSE.md` pour le détail.
