**[Français](#dépôt-dapps-home-assistant) · [English](#home-assistant-apps-repository)**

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

S'ils trouvent une nouvelle version, ils ouvrent une **Pull Request**. Les robots GitHub Actions utilisent une branche fixe par app (`auto-update/open-webui`, `auto-update/open-terminal`, `auto-update/npmplus`) : si une nouvelle version sort alors qu'une PR est déjà ouverte, celle-ci est mise à jour au lieu de créer un doublon (Renovate gère également ce cas nativement). Une fois fusionnée, Home Assistant propose la mise à jour dans **Paramètres > Apps**.

Un workflow **Auto-merge** (`auto-merge.yml`) s'exécute chaque jour à 8h UTC : il fusionne automatiquement toute PR des robots (`auto-update/*` et `renovate/*`) qui n'est pas en brouillon, a **au moins 15 jours**, ne présente **aucun conflit** et dont **tous les checks CI (`Lint`) sont au vert**.

Il est également possible de lancer les workflows GitHub Actions à la main : onglet **Actions > Update apps** (ou **Auto-merge**) **> Run workflow**.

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
    auto-merge.yml        # Fusion auto quotidienne des PR des robots après 15 jours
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

---

# Home Assistant Apps Repository

[![Add this repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fcy-bertrand%2Fha-addons)

[![Lint](https://github.com/cy-bertrand/ha-addons/actions/workflows/lint.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/lint.yml)
[![Auto update](https://github.com/cy-bertrand/ha-addons/actions/workflows/auto-update.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/auto-update.yml)
[![Release](https://github.com/cy-bertrand/ha-addons/actions/workflows/release.yml/badge.svg)](https://github.com/cy-bertrand/ha-addons/actions/workflows/release.yml)

This repository provides **apps** (formerly known as "add-ons") for **Home Assistant OS**.

## Available Apps

| App | Description | Architectures |
|-----|-------------|---------------|
| [Open WebUI](open-webui/DOCS.md) | Self-hosted AI web interface, designed for use with OpenRouter behind a reverse proxy such as NPMplus. | `amd64`, `aarch64` |
| [Open Terminal](open-terminal/DOCS.md) | Terminal and workspace for AI agents, to connect to Open WebUI. **Isolated from Home Assistant by default**; access to HA is only enabled on demand via a long-lived access token. | `amd64`, `aarch64` |
| [Vaultwarden](vaultwarden/DOCS.md) | Open-source Bitwarden-compatible password manager (lightweight Rust server). | `amd64`, `aarch64` |
| [NPMplus](npmplus/DOCS.md) | Nginx reverse proxy with web interface: HTTP/3, Let's Encrypt, CrowdSec bouncer, AppSec WAF, country filtering. | `amd64`, `aarch64` |

## Installation

### Quick method

Click the **Add this repository to Home Assistant** button above, then confirm in Home Assistant.

### Manual method

1. Open **Settings > Apps > App Store**.
2. Menu **⋮ > Repositories**.
3. Paste the URL: `https://github.com/cy-bertrand/ha-addons`
4. Click **Add**, then close the dialog.
5. Refresh the store (**⋮ > Check for updates**) and open the desired app.
6. Click **Install**, then **Start**.

> The initial download takes several minutes (image size is a few GB).

## First Start

- **Open WebUI**: open `http://HOME_ASSISTANT_IP:8080` and **immediately create your account**; the first account created becomes administrator.
- **Open Terminal**: retrieve the API key from the **Log** tab, then connect it in Open WebUI (URL `http://b4a4e55c-open-terminal:8000`).
- **Vaultwarden**: open `https://HOME_ASSISTANT_IP:7277` (or `http://` if SSL is disabled); the temporary admin token is displayed in the **Log** tab on first start.
- **NPMplus**: open `https://HOME_ASSISTANT_IP:81` (self-signed certificate); the admin password is the one set in `initial_admin_password`, or the one generated on first start and displayed in the **Log** tab.

Details: [Open WebUI](open-webui/DOCS.md) · [Open Terminal](open-terminal/DOCS.md) · [Vaultwarden](vaultwarden/DOCS.md) · [NPMplus](npmplus/DOCS.md).

## Automatic Updates

Every Monday:
- three GitHub Actions bots check the latest stable release of Open WebUI, Open Terminal, and NPMplus;
- **Renovate** (`renovate.json`) checks for updates to Vaultwarden as well as base images and associated dependencies.

If a new version is found, they open a **Pull Request**. The GitHub Actions bots use a fixed branch per app (`auto-update/open-webui`, `auto-update/open-terminal`, `auto-update/npmplus`): if a newer version is released while a PR is already open, that PR is updated instead of creating a duplicate (Renovate handles this natively as well). Once merged, Home Assistant offers the update under **Settings > Apps**.

An **Auto-merge** workflow (`auto-merge.yml`) runs daily at 8:00 UTC: it automatically merges any bot PR (`auto-update/*` and `renovate/*`) that is not a draft, is **at least 15 days old**, has **no conflicts**, and passes **all CI checks (`Lint`)**.

You can also trigger the GitHub Actions workflows manually: **Actions > Update apps** (or **Auto-merge**) **> Run workflow**.

For **NPMplus**, a second weekly bot (`watch-npmplus-upstream.yml`) also monitors the original app repository (LuckyTriple7/HA-AddOns): if there are changes to scripts or options, it opens an **issue** for review. NPMplus version bumps are handled by the update bot.

**Dependabot** updates the versions of the GitHub Actions used in workflows: see `.github/dependabot.yml`.

## Releases and Tags

On every merge to `main` that changes an app's version, the **Release** workflow creates the corresponding tag (`open-terminal-v0.19.3`, `open-webui-v0.14.0`, `vaultwarden-v1.37.5`) and a **GitHub Release** whose notes are extracted from the app's `CHANGELOG.md`. A version that has already been published is never tagged twice: if the tag already exists, the workflow stops.

These releases serve as a readable record (history, notifications, RSS feeds); the update offered in Home Assistant remains driven by the `version` field in `config.yaml`.

## Code Quality

On every *push* and *pull request*, the **Lint** workflow checks:

- compliance of `config.yaml` files with the Home Assistant apps schema (`frenck/action-addon-linter`), for each app;
- shell scripts with **ShellCheck** (`open-terminal/run.sh`, `npmplus/run.sh`, `npmplus/selftest.sh`).

## Repository Structure

```
repository.yaml           # Repository description
renovate.json             # Renovate configuration (weekly updates)
open-webui/
  config.yaml             # App configuration
  DOCS.md                 # Documentation (Documentation tab)
  CHANGELOG.md            # Changelog
  translations/           # UI strings (fr, en)
  icon.svg, logo.svg      # Image sources (see below)
open-terminal/
  config.yaml             # App configuration (options, ports, map)
  Dockerfile              # Extends the official Open Terminal image (pinned tag)
  run.sh                  # Entrypoint: options -> environment, on-demand HA access
  DOCS.md
  CHANGELOG.md
  translations/
  icon.svg
npmplus/
  config.yaml             # App configuration (options, ports, map)
  Dockerfile              # Pinned NPMplus image + app entrypoint
  run.sh                  # Entrypoint (options, logs, CrowdSec, IP spoofing protection)
  selftest.sh             # App self-test
  DOCS.md
  CHANGELOG.md
  translations/           # UI strings (fr, en)
  icon.png, logo.png      # Images (from the NPMplus project)
vaultwarden/
  config.yaml             # App configuration
  Dockerfile              # Multi-stage build (Vaultwarden + web interface)
  DOCS.md                 # Documentation
  CHANGELOG.md            # Changelog
  rootfs/                 # s6-overlay scripts and NGINX configuration
.github/
  dependabot.yml          # GitHub Actions updates
  workflows/
    auto-merge.yml        # Daily auto-merge of bot PRs after 15 days
    auto-update.yml       # Weekly update bot (Open WebUI & Open Terminal)
    update-npmplus.yml    # Weekly NPMplus update bot
    watch-npmplus-upstream.yml  # Weekly watch of the upstream NPMplus repo
    lint.yml              # Configuration and script checks
    release.yml           # Tag + GitHub Release for each new version
```

## Icon and Logo

Home Assistant displays `icon.png` (128x128) and `logo.png` (approx. 250x100) located in the app folder. The `icon.svg` and `logo.svg` sources are provided; see `open-webui/IMAGES.md` and `open-terminal/IMAGES.md` for converting them to PNG.

## License

This repository (configuration files) is licensed under the MIT License. **Open WebUI**, **Open Terminal**, **Vaultwarden**, and **NPMplus** are separate projects subject to their own licenses; their names and logos belong to their respective authors. See `npmplus/LICENSE.md` for details.
