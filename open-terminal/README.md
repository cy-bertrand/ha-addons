# Open Terminal

![Open Terminal](https://raw.githubusercontent.com/cy-bertrand/ha-addons/main/open-terminal/logo.png)

Terminal et espace de travail pour agents IA, à connecter à **Open WebUI**.
L'app est **isolée de Home Assistant par défaut** : aucune permission Supervisor, aucun accès à
`/config`.

## Points clés

| | |
|---|---|
| **Port** | 8000 — non publié par défaut (réseau interne des apps) |
| **Données** | `/data/home` — le workspace survit aux mises à jour |
| **Accès HA** | désactivé par défaut ; activable avec un jeton à durée limitée |
| **Architectures** | `amd64`, `aarch64` |

## Ce que ça apporte

- Un vrai terminal à portée de chat : Open WebUI y envoie des commandes via l'outil **Terminal**.
- Un environnement jetable : l'app ne voit ni `/config`, ni les secrets de Home Assistant.
- Un dossier partagé optionnel (`/share/open-terminal`) pour échanger des fichiers.

## Démarrage rapide

1. Ajoute le dépôt dans **Paramètres > Apps > Boutique d'apps > ⋮ > Dépôts** : `https://github.com/cy-bertrand/ha-addons`.
2. Installe **Open Terminal** puis démarre l'app.
3. Récupère la **clé d'API** dans l'onglet **Journal**, ou choisis-la dans les options.
4. Dans Open WebUI, ajoute l'outil Terminal avec l'URL `http://b4a4e55c-open-terminal:8000` et cette clé.

> Le préfixe `b4a4e55c-` est l'empreinte de l'URL du dépôt : si tu ajoutes le dépôt avec une autre URL
> (barre oblique finale, `.git`…), l'empreinte change. Le détail est dans l'onglet **Documentation**.

## Accès à Home Assistant (optionnel)

1. Dans HA : **Profil > Sécurité > Jetons d'accès longue durée > Créer un jeton**.
2. Dans les options d'Open Terminal : **Accès à Home Assistant** à vrai + le jeton.
3. Redémarre l'app : le terminal dispose alors de la commande `ha`.

Le jeton n'est transmis à aucun processus tant que l'accès est désactivé ; supprime-le dans HA
pour le révoquer immédiatement.

Tout le détail est dans l'onglet **Documentation**.
