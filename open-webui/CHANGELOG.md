# Journal des modifications

## v0.14.3
- Mise à jour vers [Open WebUI v0.14.3](https://github.com/open-webui/open-webui/releases/tag/v0.14.3).

## v0.14.1
- Mise à jour vers [Open WebUI v0.14.1](https://github.com/open-webui/open-webui/releases/tag/v0.14.1).

## v0.14.0-2
- Les caches (modèle d'embeddings, tiktoken, whisper) restent dans `/data` : `SENTENCE_TRANSFORMERS_HOME`, `TIKTOKEN_CACHE_DIR` et `WHISPER_MODEL_DIR` sont réalignés sur `/data/cache/...`. Le modèle d'embeddings n'est plus retéléchargé à chaque mise à jour de l'app.
- Ces caches sont exclus des sauvegardes Home Assistant (`backup: cold` + `backup_exclude`).
- `HF_HOME` pointe désormais sur `/data/cache/embedding/models` au lieu de `/data/huggingface`.

## v0.14.0
- Première version de l'app Open WebUI basée sur la release stable v0.14.0.
