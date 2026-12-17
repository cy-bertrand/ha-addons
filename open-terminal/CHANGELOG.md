# Journal des modifications

## v0.19.3
- Première version de l'app Open Terminal, basée sur la release stable v0.19.3 (image `latest`, variante complète).
- App isolée de Home Assistant : aucune permission Supervisor, aucun montage de `/config`.
- Accès à Home Assistant **à la demande** : option `ha_access` + jeton d'accès longue durée, qui ajoute la commande `ha` dans le terminal (`ha states`, `ha call light.turn_on '{...}'`…).
- Workspace persistant dans `/data/home` (lien depuis `/home/user`) : les fichiers survivent aux mises à jour de l'app.
- Clé d'API générée automatiquement si le champ est vide, stockée dans `/data/api_key` et affichée dans le journal.
- Dossier d'échange `/share/open-terminal`.
