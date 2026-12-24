# NPMplus

Reverse proxy nginx avec interface web, adapté pour Home Assistant OS : certificats Let's Encrypt automatiques, HTTP/3 (QUIC), bouncer CrowdSec, WAF AppSec, filtrage par pays et statistiques GoAccess.

- Interface d'administration sur le port **81** (HTTPS).
- Ports **80** et **443** (TCP et UDP) pour le trafic web.
- Ta configuration (hôtes, certificats, utilisateurs) est conservée dans `/data`.
- Basé sur l'image officielle [NPMplus](https://github.com/ZoeyVid/NPMplus) : cette app n'ajoute que la couche Home Assistant (options → variables d'environnement, journaux, bouncer CrowdSec).
- Compatible `amd64` et `aarch64`.

Pour la configuration détaillée, voir l'onglet **Documentation** de l'app.
