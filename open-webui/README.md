# Open WebUI

![Open WebUI](https://raw.githubusercontent.com/cy-bertrand/ha-addons/main/open-webui/logo.png)

Interface de chat auto-hébergée pour échanger avec des modèles d'IA depuis Home Assistant :
OpenRouter, Ollama ou toute API compatible OpenAI.

## Points clés

| | |
|---|---|
| **Interface** | `http://adresse_de_ha:8080` |
| **Données** | `/data` — comptes, conversations, fichiers, caches |
| **Sauvegarde** | à froid (l'app est arrêtée pendant la sauvegarde) |
| **Architectures** | `amd64`, `aarch64` |

## Ce que ça apporte

- Un chat web multi-modèles : un seul endroit pour OpenRouter, Ollama ou n'importe quelle API OpenAI.
- Les fichiers envoyés, l'historique et les réglages sont conservés dans `/data` et donc sauvegardés avec Home Assistant.
- Les sessions survivent aux mises à jour (la clé de session est dans `/data/.webui_secret_key`).
- Peut servir de cerveau à des outils : Open Terminal (exécution de commandes), etc.

## Démarrage rapide

1. Ajoute le dépôt dans **Paramètres > Apps > Boutique d'apps > ⋮ > Dépôts** : `https://github.com/cy-bertrand/ha-addons`.
2. Installe **Open WebUI** puis démarre l'app.
3. Ouvre l'interface et **crée immédiatement le premier compte : il devient administrateur**.

## Connecter OpenRouter

1. Crée une clé sur OpenRouter.
2. Dans Open WebUI : **Paramètres admin > Connexions**.
3. Ajoute une connexion compatible OpenAI : `https://openrouter.ai/api/v1` + ta clé.

## Derrière un reverse proxy

Pointe un Proxy Host vers l'IP de Home Assistant, port **8080** (http), et active
« Websockets Support » : sans ça, les réponses en streaming ne s'affichent pas.
N'expose pas le port 8080 directement sur Internet.

Tout le détail est dans l'onglet **Documentation**.
