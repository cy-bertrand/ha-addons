# Vaultwarden

![Vaultwarden](https://raw.githubusercontent.com/cy-bertrand/ha-addons/main/vaultwarden/logo.png)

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
dans l'onglet **Documentation**.

## Sécurité

- Place l'app derrière un reverse proxy avec HTTPS et n'expose jamais le port 7277 directement sur
  Internet.
- Active la double authentification dans le compte Bitwarden (TOTP, WebAuthn).

Tout le détail est dans l'onglet **Documentation**.
