# Open WebUI

App Home Assistant fournissant Open WebUI sur le port **8080**. Les données sont conservées dans `/data` (incluses dans les sauvegardes Home Assistant).

## Accès

Démarrez l'app puis cliquez sur **Ouvrir l'interface Web** ou ouvrez `http://IP_HOME_ASSISTANT:8080`. **Le premier compte créé devient administrateur** : créez-le immédiatement.

## OpenRouter

1. Créez une clé API sur OpenRouter.
2. Dans Open WebUI : **Paramètres admin > Connexions**.
3. Ajoutez une connexion compatible OpenAI : URL `https://openrouter.ai/api/v1` + votre clé.

## Données et sauvegardes

Tout ce qu'écrit Open WebUI (base SQLite, fichiers envoyés, store vectoriel, caches de modèles) est dans `/data`, donc conservé entre les redémarrages et les mises à jour, et inclus dans les sauvegardes Home Assistant. La clé qui signe les sessions est dans `/data/.webui_secret_key` : vous restez connecté après une mise à jour.

La sauvegarde est **à froid** (`backup: cold`) : l'app est arrêtée pendant la sauvegarde, car SQLite et le store vectoriel ne se copient pas proprement en cours d'écriture.

Les caches de modèles (`cache/embedding`, `cache/whisper`, `cache/tiktoken`) sont exclus des sauvegardes : Open WebUI les retélécharge au besoin.

## Reverse proxy NPMplus

Créez un Proxy Host vers l'IP de Home Assistant, port **8080** (http).
**Activez impérativement « Websockets Support »**, sinon les réponses en streaming ne s'affichent pas. Ajoutez un certificat SSL et forcez HTTPS. N'exposez pas le port 8080 directement sur Internet.
