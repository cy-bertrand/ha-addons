# Open Terminal

Terminal et espace de travail pour agents IA, à connecter à **Open WebUI**.
L'app est **isolée de Home Assistant par défaut** : elle n'a aucune permission
Supervisor et ne voit pas ton dossier `/config`.

## Installation

1. **Paramètres > Apps > Boutique d'apps > ⋮ > Dépôts** et ajoute
   `https://github.com/cy-bertrand/ha-addons`.
2. Actualise la boutique, ouvre **Open Terminal** puis **Installer**.
3. Démarre l'app.

> La première installation télécharge l'image complète (plusieurs Go) et la
> reconstruction peut prendre plusieurs minutes.

## Récupérer la clé d'API

Dans l'onglet **Journal** de l'app, cherche la ligne :

```
[open-terminal] Clé d'API : 6f1c...
```

Si tu préfères la choisir toi-même, renseigne **Clé d'API** dans l'onglet
**Configuration** et redémarre l'app.

## Connecter Open WebUI

Dans Open WebUI : **Paramètres > Outils (Tools) > Terminal** (ou la section
équivalente selon la version), puis :

| Champ | Valeur |
|-------|--------|
| URL | `http://b4a4e55c-open-terminal:8000` |
| Clé d'API | la clé récupérée ci-dessus |

**Pourquoi `b4a4e55c-` ?** Le Supervisor préfixe chaque app par l'empreinte
SHA-1 de l'URL du dépôt (`lower()[:8]`). `sha1("https://github.com/cy-bertrand/ha-addons")`
= `b4a4e55c`. Si tu as ajouté le dépôt avec une URL différente (barre oblique
finale, `.git`…), l'empreinte change : tu peux la retrouver avec
`ha apps info open_terminal` dans le terminal SSH, ou en testant l'IP de Home
Assistant après avoir rendu le port accessible (ci-dessous).

Si la résolution interne ne fonctionne pas, publie le port : dans l'onglet
**Configuration > Réseau**, saisis `8000` comme port hôte, puis utilise
`http://IP_DE_HOME_ASSISTANT:8000` comme URL.

## Donner accès à Home Assistant « à la demande »

L'app n'a par défaut **aucun** accès à Home Assistant. Pour l'ouvrir quand
tu en as besoin :

1. Dans Home Assistant : **Profil > Sécurité > Jetons d'accès longue durée >
   Créer un jeton**.
2. Dans Open Terminal : **Configuration**, mets **Accès à Home Assistant** à
   vrai et colle le jeton dans **Jeton d'accès Home Assistant**.
3. Redémarre l'app (les options ne sont lues qu'au démarrage).

Le terminal dispose alors de la commande `ha` :

```bash
ha states                                # toutes les entités et leur état
ha state light.cuisine                   # détail d'une entité
ha call light.turn_on '{"entity_id":"light.cuisine"}'
ha get /api/config
```

Les variables `HA_URL` et `HA_TOKEN` sont aussi disponibles dans
l'environnement du terminal.

Pour **révoquer** : supprime le jeton dans Home Assistant (effet immédiat),
puis remets **Accès à Home Assistant** à faux et redémarre l'app.

> Le jeton est stocké dans les options de l'app (fichier lisible uniquement par
> root, `chmod 600`). Tant que l'accès est désactivé, il n'est transmis à aucun
> processus du terminal.

## Fichiers et persistance

| Emplacement | Contenu |
|-------------|---------|
| `/data/home` (vu comme `/home/user`) | ton workspace : les fichiers **survivent** aux mises à jour |
| `/share/open-terminal` | dossier d'échange, visible dans Home Assistant (éditeur de fichiers, Samba) |

## Sécurité

- Aucune permission Supervisor (`hassio_api`, `homeassistant_api`), `/config`
  n'est pas monté, le jeton `SUPERVISOR_TOKEN` est retiré de l'environnement
  avant le démarrage du terminal.
- Le serveur tourne en tant qu'utilisateur `user`, jamais root.
- Le port 8000 n'est **pas** publié par défaut. Si tu l'ouvres, ne l'expose
  jamais via un reverse proxy : la clé d'API est la seule barrière.
- Un agent qui exécute des commandes reste tributaire du contenu qu'on lui
  donne : une page web ou un fichier peut contenir des instructions
  malveillantes. Garde `ha_access` désactivé en dehors d'un besoin précis, et
  active **Tool Permissions > Ask for approval** dans Open WebUI si plusieurs
  personnes utilisent l'instance.

## Ressources

L'image par défaut (`0.19.x`) est complète : Python scientifique, LibreOffice,
LaTeX, Chromium, bureau XFCE, ffmpeg, Node.js, Docker CLI. Pour une empreinte
légère, remplace dans le `Dockerfile` le tag par sa variante `-slim`
(`0.19.3-slim`) — attention, la variante `slim` ne sait pas installer de
paquets à chaud et n'embarque ni navigateur ni bureau.

## Mises à jour

La ligne `FROM` du `Dockerfile` est **épinglée** sur une version précise : une
simple reconstruction ne fait donc pas bouger l'image. Un robot GitHub Actions
vérifie chaque lundi la dernière version stable d'Open Terminal, contrôle que
l'image correspondante est bien publiée (amd64 + arm64) puis ouvre une
*Pull Request* qui aligne `config.yaml` (version), `CHANGELOG.md` et le tag du
`Dockerfile`. Après fusion, Home Assistant propose la mise à jour dans
**Paramètres > Apps**, avec les notes de version.
