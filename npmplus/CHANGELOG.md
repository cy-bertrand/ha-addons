# Journal des modifications

## 1.0.0
- Première version de l'app, avec NPMplus `2026-12-19-r1` (image `docker.io/zoeyvid/npmplus`, tag épinglé).
- **Numérotation propre au dépôt** (`1.x.y`), indépendante de la version de NPMplus. Un changement de version amont incrémente le `minor` ; un correctif d'adaptation incrémente le `patch`. La version amont utilisée est dans la ligne `FROM` du Dockerfile.
- Reprend le point d'entrée de l'app LuckyTriple7/HA-AddOns (licence MIT) : options → variables d'environnement NPMplus, journaux, bouncer CrowdSec, filtrage par pays, veilleur CrowdSec. Commentaires traduits en français.
- **Sécurité** : les plages privées (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.0.0/16`, `fc00::/7`, `fec0::/10`) sont retirées de `set_real_ip_from` au démarrage. L'app tournant en `host_network`, n'importe quelle machine du réseau local pouvait sinon forger son adresse via l'en-tête `X-Forwarded-For`.
- Icône et logo issus du projet NPMplus.
- Robots : `update-npmplus.yml` (nouvelle version amont → PR, incrément du minor) et `watch-npmplus-upstream.yml` (veille hebdomadaire du dépôt amont → issue).
