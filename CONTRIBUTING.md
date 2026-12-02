# Contribuer à IAI-CHAT

## Organisation

### Noyau — review obligatoire

| Module | Dossier | Responsabilité |
|--------|---------|----------------|
| Protocole | `packages/core_protocol` | Format de paquet, sérialisation, TTL, versioning |
| Crypto | `packages/crypto_engine` | Clés, chiffrement, signatures, empreintes |
| Transport | `packages/mesh_transport` | Interface `MeshTransport`, Bluetooth direct et multi-sauts, routage vers Internet |

Personne d’autre ne merge dans ces dossiers sans review d’un owner du noyau.

### Interface et API (lead : Boris)

- **App mobile** (`apps/iai_chat`) — écrans, chat général et privé, fichiers, lieux
- **API / serveur** (`services/api`) — relais chiffré, annuaire, push, lieux
- **Backoffice** (`apps/backoffice`) — modération, gestion des lieux

### Terrain

- **QA / terrain** — scénarios multi-téléphones, checklist démo
- **Docs / démo** — README, architecture, script de présentation

## Workflow Git

1. Fork ou branche depuis `main` : `feature/<equipe>-<sujet>`
2. Un PR = une intention claire
3. CI / tests locaux avant review
4. Le noyau ne casse pas les interfaces publiques sans annonce dans le PR

## Interfaces figées (semaine 1)

Le noyau publie et stabilise :

- `Packet` / sérialisation (`core_protocol`)
- `CryptoEngine` (`crypto_engine`)
- `MeshTransport` (`mesh_transport`)

L’UI et la QA s’appuient **uniquement** sur ces contrats.

## Règles crypto

- Bibliothèques auditées uniquement
- Pas de « crypto maison »
- Toute PR crypto = review à **deux** personnes du noyau
- La clé privée d’administration n’est **jamais** dans le dépôt
