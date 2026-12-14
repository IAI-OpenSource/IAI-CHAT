# API IAI-CHAT

Squelette du serveur. Les quatre routes répondent `501` : chacune est à écrire par la personne dont Isaac a mis le nom dans `docs/REPARTITION_EQUIPES.md`. On ne lit pas la charge utile d'un message privé.

```bash
python -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/uvicorn app.main:app --reload
.venv/bin/pytest
```

`GET /sante` répond `{"statut": "ok"}`.

Le corps des quatre routes est fixé dans [docs/CONTRAT_ROUTEUR_SERVEUR.md](../../docs/CONTRAT_ROUTEUR_SERVEUR.md). `app/signature.py` est le seul endroit où la signature sera vérifiée. On l'écrit quand Ali a livré les octets signés et Josué `verify`.
