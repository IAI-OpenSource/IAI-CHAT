# Contrat entre le routeur et le serveur

Une page. Le routeur (`MessageRouter`) parle au serveur par `packages/relay_client`. Les écrans n'appellent pas ces routes. Freeze relit ce contrat. Les chemins peuvent changer jusqu'au vendredi 18 décembre, ensuite ils sont gelés.

Le client envoie et reçoit des octets. Il ne les chiffre pas et ne les lit pas. La vérification de signature se fait dans `services/api/app/signature.py`, pas dans le client. Elle n'est pas encore branchée.

`GET /sante` répond `200` et `{"statut": "ok"}`. Ça ne fait pas partie du routeur : ça dit si le serveur tourne.

## POST /v1/identites

Enregistre une clé publique et son jeton de notification. L'inscription prouve qu'on possède la clé.

```json
{ "cle_publique": "<base64>", "preuve": "<base64>", "jeton_notification": "<texte>" }
```

`201` si c'est enregistré. `401` si la preuve est fausse. `409` si cette clé est déjà enregistrée autrement.

## POST /v1/boite/{peerId}

Stocke des octets pour un destinataire. `{peerId}` est l'identité courte en hexadécimal. Le serveur ne lit pas `octets`.

```json
{ "octets": "<base64>", "expire_le": "<date ISO 8601, UTC>" }
```

`202` si c'est stocké. `404` si le destinataire est inconnu. `413` si le message est trop gros.

## GET /v1/boite/{peerId}

Rend les messages en attente de ce destinataire et les retire.

```json
{ "messages": [ { "octets": "<base64>", "expire_le": "<date ISO 8601, UTC>" } ] }
```

`200`. `403` si le demandeur n'est pas le destinataire. La façon de prouver qu'on est le destinataire sera précisée avec la signature, vendredi 18 décembre.

## WebSocket /v1/flux

Le client ouvre la socket, puis envoie une seule ligne :

```json
{ "peer_id": "<hexadécimal>" }
```

Ensuite le serveur pousse, une ligne JSON par message :

```json
{ "octets": "<base64>" }
```

Le serveur ferme la socket si l'identité est inconnue.

## Règles

1. Pas de clair dans les journaux, ni côté client ni côté serveur.
2. Tout message en attente expire. La date est `expire_le`.
3. Une réponse `501` veut dire que la route n'est pas encore écrite. Le client la traite comme un échec.
4. Le corps d'un message privé reste des octets opaques. Le format de paquet d'Ali ne change pas ce contrat : il change ce qu'il y a dans `octets`.
