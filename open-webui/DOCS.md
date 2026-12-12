# Open WebUI

App Home Assistant fournissant Open WebUI sur le port **8080**. Les données sont conservées dans `/data` (incluses dans les sauvegardes Home Assistant).

## Accès

Démarrez l'app puis cliquez sur **Ouvrir l'interface Web** ou ouvrez `http://IP_HOME_ASSISTANT:8080`. **Le premier compte créé devient administrateur** : créez-le immédiatement.

## OpenRouter

1. Créez une clé API sur OpenRouter.
2. Dans Open WebUI : **Paramètres admin > Connexions**.
3. Ajoutez une connexion compatible OpenAI : URL `https://openrouter.ai/api/v1` + votre clé.

## Reverse proxy NPMplus

Créez un Proxy Host vers l'IP de Home Assistant, port **8080** (http).
**Activez impérativement « Websockets Support »**, sinon les réponses en streaming ne s'affichent pas. Ajoutez un certificat SSL et forcez HTTPS. N'exposez pas le port 8080 directement sur Internet.
