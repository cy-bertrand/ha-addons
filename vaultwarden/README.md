# Vaultwarden

![Vaultwarden](https://raw.githubusercontent.com/cy-bertrand/ha-addons/main/vaultwarden/logo.png)

**[Français] · [English](#English)**


Gestionnaire de mots de passe libre et compatible Bitwarden, à héberger chez soi pour un usage
personnel ou familial.

## Points clés

| | |
|---|---|
| **Interface** | `https://adresse_de_ha:7277` |
| **Données** | `/data` — base SQLite, pièces jointes |
| **Clients** | web, extensions de navigateur, applications mobiles, bureau |
| **Architectures** | `amd64`, `aarch64` |

## Ce que ça apporte

- Tous tes mots de passe dans un coffre chiffré, accessible depuis tous tes appareils.
- Ton coffre reste chez toi : aucune donnée n'est envoyée à un tiers.
- Un suivi des versions plus rapide que l'app communautaire dont il est issu.
- Toutes les données sont dans `/data`, donc sauvegardées avec Home Assistant.

## Démarrage rapide

1. Ajoute le dépôt dans **Paramètres > Apps > Boutique d'apps > ⋮ > Dépôts** : `https://github.com/cy-bertrand/ha-addons`.
2. Installe **Vaultwarden** puis démarre l'app.
3. Ouvre `https://<ton_HOME_ASSISTANT>:7277` et crée ton compte.

> **Sauvegarde `backup: cold`** : l'app est arrêtée pendant la sauvegarde, car la base SQLite ne se
> copie pas proprement en cours d'écriture.

## Migrer depuis l'app communautaire

Les étapes de copie de `/data` (slug `a0d7b954_bitwarden` → `b4a4e55c_vaultwarden`) sont détaillées
dans l'onglet [**Documentation**](https://github.com/cy-bertrand/ha-addons/blob/main/vaultwarden/DOCS.md).

## Sécurité

- Place l'app derrière un reverse proxy avec HTTPS et n'expose jamais le port 7277 directement sur
  Internet.
- Active la double authentification dans le compte Bitwarden (TOTP, WebAuthn).

Tout le détail est dans l'onglet **Documentation**.

---

## English

An open-source, Bitwarden-compatible password manager, self-hosted for
personal or family use.

### Key points

| | |
|---|---|
| **Interface** | `https://your_home_assistant_address:7277` |
| **Data** | `/data` — SQLite database, attachments |
| **Clients** | web, browser extensions, mobile apps, desktop |
| **Architectures** | `amd64`, `aarch64` |

### What it provides

- All your passwords in an encrypted vault, accessible from all your devices.
- Your vault stays on your own server: no data is sent to a third party.
- Faster version updates than the community add-on it is based on.
- All data is stored in `/data`, so it is backed up with Home Assistant.

### Quick start

1. Add the repository under **Settings > Apps > App Store > ⋮ > Repositories**: `https://github.com/cy-bertrand/ha-addons`.
2. Install **Vaultwarden**, then start the add-on.
3. Open `https://<your_HOME_ASSISTANT>:7277` and create your account.

> **Backup `backup: cold`**: the add-on is stopped during backup because the
> SQLite database is not copied cleanly while it is being written to.

### Migrating from the community add-on

The steps for copying `/data` (slug `a0d7b954_bitwarden` → `b4a4e55c_vaultwarden`)
are detailed in the [**Documentation**](https://github.com/cy-bertrand/ha-addons/blob/main/vaultwarden/DOCS.md) tab.

### Security

- Put the add-on behind a reverse proxy with HTTPS and never expose port 7277
  directly to the internet.
- Enable two-factor authentication in your Bitwarden account (TOTP, WebAuthn).

Full details are in the **Documentation** tab.
