# NPMplus

![NPMplus](https://raw.githubusercontent.com/cy-bertrand/ha-addons/main/npmplus/logo.png)

Reverse proxy nginx avec interface web, taillé pour Home Assistant OS : certificats Let's Encrypt
automatiques, HTTP/3 (QUIC), bouncer CrowdSec, WAF AppSec, filtrage par pays et statistiques GoAccess.

## Points clés

| | |
|---|---|
| **Interface** | `https://adresse_de_ha:81` (certificat auto-signé au premier démarrage) |
| **Trafic** | 80/tcp, 443/tcp et 443/udp |
| **Données** | `/data` — hôtes, certificats, comptes, config CrowdSec |
| **Réseau** | réseau de l'hôte (les IP clientes réelles sont nécessaires) |
| **Architectures** | `amd64`, `aarch64` |

## Ce que ça apporte

- Un seul port 443 pour tous tes services (Home Assistant, Vaultwarden, Open WebUI…) avec TLS terminé par NPMplus.
- Certificats renouvelés automatiquement (profil `shortlived` ~6 jours ou `classic` 90 jours).
- Une interface web pour créer les hôtes virtuels, sans écrire de nginx.
- Bouncer CrowdSec et WAF AppSec : chaque requête est vérifiée avant d'atteindre le service.
- La vraie IP cliente est préservée : les plages privées ne sont pas des proxys de confiance, l'en-tête `X-Forwarded-For` ne peut pas être usurpé.

## Démarrage rapide

1. Ajoute le dépôt dans **Paramètres > Apps > Boutique d'apps > ⋮ > Dépôts** : `https://github.com/cy-bertrand/ha-addons`.
2. Installe **NPMplus** puis démarre l'app.
3. Ouvre `https://<ton_HOME_ASSISTANT>:81` et crée tes hôtes virtuels.

> Renseigne `initial_admin_email` et `initial_admin_password` avant le premier démarrage : le compte
> administrateur est créé avec ces valeurs. Sans ça, un mot de passe aléatoire est généré et affiché
> dans le journal de l'app.

## Options utiles

- `acme_email`, `acme_profile` : Let's Encrypt (avertissements et durée des certificats).
- `crowdsec_enabled`, `crowdsec_lapi_url`, `crowdsec_api_key`, `crowdsec_appsec_url` : bouncer et WAF.
- `geo_mode`, `geo_preset`, `geo_countries` : filtrage géographique.
- `share_logs`, `log_to_stdout` : journaux partagés dans `/share/npmplus/logs` et dans journald.

Toutes les options sont décrites dans l'onglet **Configuration** (traduites en français) et détaillées
dans l'onglet **Documentation**.

## Basé sur

[NPMplus](https://github.com/ZoeyVid/NPMplus) (AGPL-3.0-or-later), avec une couche Home Assistant
(lecture des options, journaux, bouncer). Le détail des adaptations est dans l'onglet
**Documentation**.
