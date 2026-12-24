# Journal des modifications

## 2026.12.19-r1
- Première version de l'app, basée sur NPMplus `2026-12-19-r1` (image `docker.io/zoeyvid/npmplus`, tag épinglé).
- Reprend le point d'entrée de l'app LuckyTriple7/HA-AddOns (licence MIT) : options → variables d'environnement NPMplus, journaux, bouncer CrowdSec, filtrage par pays, veilleur CrowdSec. Commentaires traduits en français.
- **Sécurité** : les plages privées (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.0.0/16`, `fc00::/7`, `fec0::/10`) sont retirées de `set_real_ip_from` au démarrage. L'app tournant en `host_network`, n'importe quelle machine du réseau local pouvait sinon forger son adresse via l'en-tête `X-Forwarded-For` (journaux, décisions CrowdSec, `ip_ban` de Home Assistant).
- Robot de mise à jour dédié (`.github/workflows/update-npmplus.yml`) : suit les releases datées de ZoeyVid/NPMplus, vérifie l'image multi-arch sur Docker Hub, ouvre une PR.
- Robot de build (`.github/workflows/build-npmplus.yml`) : construit et publie l'image `ghcr.io/cy-bertrand/npmplus`.
