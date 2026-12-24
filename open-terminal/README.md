# Open Terminal

Terminal et espace de travail pour agents IA, à connecter à **Open WebUI**.

- **Isolé de Home Assistant par défaut** : aucune permission Supervisor, aucun accès à `/config`.
- La clé d'API est affichée dans le journal au premier démarrage, ou défini dans les options.
- Le port **8000** n'est pas publié par défaut : Open WebUI joint l'app par le réseau interne.
- Un dossier partagé optionnel (`/share/open-terminal`) permet l'échange de fichiers.
- Compatible `amd64` et `aarch64`.

Pour la configuration détaillée, voir l'onglet **Documentation** de l'app.
