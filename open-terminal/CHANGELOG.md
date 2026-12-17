# Journal des modifications

## v0.19.4
- Corrige la racine des fichiers : le serveur démarre désormais **dans** le workspace (`/data/home`) au lieu de `/`. C'était la cause de l'échec du navigateur web (`PermissionError: '/.local'`), du dépôt de fichiers dans le chat et des notes vocales.
- Le navigateur Chromium, le panneau fichiers, les pièces jointes et l'enregistrement audio sont de nouveau opérationnels.

## v0.19.3
- Première version de l'app Open Terminal, basée sur la release stable v0.19.3 (variante complète, tag épinglé).
- App isolée de Home Assistant : aucune permission Supervisor, aucun montage de `/config`.
- Accès à Home Assistant **à la demande** : option `ha_access` + jeton d'accès longue durée, qui ajoute la commande `ha` dans le terminal (`ha states`, `ha call light.turn_on '{...}'`…).
- Workspace persistant dans `/data/home` (lien depuis `/home/user`) : les fichiers survivent aux mises à jour de l'app.
- Clé d'API générée automatiquement si le champ est vide, stockée dans `/data/api_key` et affichée dans le journal.
- Dossier d'échange `/share/open-terminal`.
