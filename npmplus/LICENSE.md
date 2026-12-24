# Licences — app NPMplus

Ce dossier mélange deux régimes de licence.

## Fichiers propres à ce dépôt

`config.yaml`, `Dockerfile`, `DOCS.md`, `CHANGELOG.md`, `translations/`, `icon.png`, `logo.png` et le `LICENSE.md` de ce dossier sont sous la **licence MIT** du dépôt (voir `LICENSE` à la racine).

## Code repris de LuckyTriple7/HA-AddOns

`run.sh` et `selftest.sh` sont une reprise de l'app NPMplus de
[LuckyTriple7/HA-AddOns](https://github.com/LuckyTriple7/HA-AddOns), sous licence MIT —
copyright (c) 2026 Andreas Waidele (LuckyTriple7).
Modifications apportées ici :

- commentaires traduits en allemand → français ;
- ajout du correctif `set_real_ip_from` dans `run.sh` (retrait des plages privées de la liste de confiance de nginx).

Le texte complet de la licence MIT est celui de ce dépôt.

## NPMplus

L'app s'appuie sur l'image officielle `docker.io/zoeyvid/npmplus`. NPMplus est distribué sous
**GNU Affero General Public License, version 3 ou ultérieure** ; c'est un fork de
nginx-proxy-manager (MIT).

- Source : <https://github.com/ZoeyVid/NPMplus>
- Licence : <https://github.com/ZoeyVid/NPMplus/blob/develop/COPYING>
- Version utilisée : `ARG`/ligne `FROM` du `Dockerfile`.

L'image construite à partir de ce dossier contient donc NPMplus et constitue une **œuvre dérivée
sous AGPL-3.0-or-later** ; la licence MIT ci-dessus ne couvre que les fichiers propres listés
plus haut, pas l'ensemble de l'image.

L'image embarque aussi nginx, GoAccess, Certbot et le bouncer CrowdSec, chacun avec sa propre
licence.

## Sans lien avec le projet NPMplus

Cette app est maintenue indépendamment. Le projet NPMplus ne la soutient pas ; les anomalies
de NPMplus lui-même se signalent sur son dépôt.
