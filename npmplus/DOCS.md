# NPMplus

Reverse proxy nginx avec interface web, embarrassé pour Home Assistant OS. NPMplus est un fork de
nginx-proxy-manager : certificats Let's Encrypt automatiques, HTTP/3 (QUIC), bouncer CrowdSec,
WAF AppSec, filtrage par pays, statistiques GoAccess.

Cette app n'ajoute que la couche Home Assistant : elle traduit les options de l'app en variables
d'environnement NPMplus, prépare les journaux et le bouncer, puis démarre l'image officielle
`docker.io/zoeyvid/npmplus` (tag épinglé sur la version de l'app).

## Installation

1. **Paramètres > Apps > Boutique d'apps > ⋮ > Dépôts** : ajoute
   `https://github.com/cy-bertrand/ha-addons`.
2. Actualise la boutique, ouvre **NPMplus**, puis **Installer**.
3. Démarre l'app : l'interface est sur `https://IP_DE_HOME_ASSISTANT:81`.

> La première installation télécharge l'image amont (plusieurs centaines de Mo).

## Ports

| Port | Rôle |
|------|------|
| 80/tcp | HTTP (défi ACME, redirection vers HTTPS) |
| 443/tcp | HTTPS |
| 443/udp | HTTP/3 (QUIC) |
| 81/tcp | Interface web NPMplus (HTTPS, certificat auto-signé) |
| 91/tcp | Statistiques GoAccess (HTTPS, sans authentification) |

L'app tourne en `host_network` : un reverse proxy a besoin des vraies IP clientes et doit
écouter lui-même 80/443.

## Premier démarrage

- Renseigne `initial_admin_email` et `initial_admin_password` **avant** le premier démarrage :
  le compte administrateur est créé avec ces valeurs. Laisser vide génère un mot de passe
  aléatoire, affiché dans le journal de l'app.
- **Change le mot de passe par défaut de l'interface** si tu ne l'as pas choisi toi-même.

## Options principales

Toutes les options sont décrites dans l'onglet **Configuration** (traduites en français).
Les plus utiles :

- `acme_email` : adresse pour Let's Encrypt (avertissements d'expiration).
- `acme_profile` : durée des certificats — `shortlived` (~6 jours) ou `classic` (90 jours).
- `trust_ip`, `trust_cloudflare` : quels proxies amont nginx peut croire (en-tête
  `X-Forwarded-For`).
- `crowdsec_enabled`, `crowdsec_lapi_url`, `crowdsec_api_key`, `crowdsec_appsec_url` : branchement du
  bouncer CrowdSec et du WAF AppSec.
- `geo_mode`, `geo_preset`, `geo_countries`, `geo_exempt_hosts`, `geo_deny_ips`, `geo_allow_ips` :
  filtrage par pays et listes d'adresses.
- `share_logs`, `log_to_stdout` : rendre les journaux lisibles par CrowdSec (fichier ou journald).

## CrowdSec

Avec un moteur CrowdSec qui tourne (par ex. l'app CrowdSec officielle) :

1. Crée un bouncer : `cscli bouncers add npmplus`.
2. Colle la clé dans `crowdsec_api_key`.
3. Indique l'adresse LAPI (`crowdsec_lapi_url`) et, si AppSec tourne,
   `crowdsec_appsec_url` — utilise le **nom d'hôte du conteneur CrowdSec**, pas son IP (elle
   change à chaque redémarrage).

Le journal de l'app indique le nom d'hôte attendu par l'acquisition CrowdSec
(`journalctl_filter`) et le comportement de secours en cas d'AppSec injoignable.

## Journaux

Avec `logrotate` et `share_logs`, les journaux nginx sont dans `/share/npmplus/logs` (lisibles via
Samba). `log_to_stdout` les copie aussi dans le journal de l'app.

## Auto-test

Depuis un terminal :

```
docker exec <conteneur> /selftest.sh
```

Le script vérifie les options, la configuration du bouncer, la jonction LAPI/AppSec, les journaux
et les échéances de certificats.

## Ce que cette app change par rapport à NPMplus amont

L'image amont déclare `set_real_ip_from` pour toutes les plages privées. L'app tournant en
`host_network`, les clients du réseau local arrivent avec leur vraie adresse : ces plages ne
doivent pas être des proxys de confiance. L'app les retire de `nginx.conf` à chaque démarrage
(il reste `127.0.0.0/8`, `::1/128` et `unix:`). Si un CDN doit un jour être traité comme proxy de
confiance, ajoute ses plages dans `/data/custom_nginx/http_top.conf`.

## Crédits et licence

- Point d'entrée repris de [LuckyTriple7/HA-AddOns](https://github.com/LuckyTriple7/HA-AddOns)
  (MIT), commentaires traduits, correctif `set_real_ip_from` ajouté.
- NPMplus : [ZoeyVid/NPMplus](https://github.com/ZoeyVid/NPMplus) — AGPL-3.0-or-later.
- Voir [LICENSE.md](LICENSE.md) pour le détail.
