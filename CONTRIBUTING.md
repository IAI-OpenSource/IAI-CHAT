# Contribuer à IAI-CHAT

## Organisation

Cinq pôles. Chaque dossier a un pôle propriétaire : on n’y merge pas sans sa review.
Détail par personne : [docs/REPARTITION_EQUIPES.md](docs/REPARTITION_EQUIPES.md).

| Pôle | Dossiers | Responsabilité |
|------|----------|----------------|
| Protocole et sécurité | `packages/core_protocol`, `packages/crypto_engine` | Format de paquet, fragments, clés, chiffrement, signatures, directives admin |
| Radio et mesh | `packages/mesh_transport`, `packages/ble_radio` | Bluetooth natif, `MeshTransport`, routeur, relais multi-sauts |
| App | `apps/iai_chat` | Écrans, chat général et privé, fichiers, lieux, maquettes |
| Serveur et admin | `services/api`, `packages/relay_client`, `apps/backoffice` | Relais chiffré, annuaire, canal public, modération, backoffice |
| Qualité et terrain | | Scénarios multi-téléphones, builds, répétitions de démo |

Un comité technique (les leads, la QA, le chef de projet) possède les contrats entre pôles.

## Workflow Git

1. Fork ou branche depuis `main` : `feature/<pole>-<sujet>`
2. Un PR = une intention claire
3. CI / tests locaux avant review
4. PR radio ou routage : test décrit sur au moins deux téléphones
5. Un lot est fini quand la QA a rejoué son critère sur de vrais téléphones

## Interfaces gelées (fin du lot L0)

- `Packet` / sérialisation (`core_protocol`)
- `CryptoEngine` (`crypto_engine`)
- `MeshTransport` (`mesh_transport`)
- Contrat d’API du serveur

L’app s’appuie **uniquement** sur ces contrats. Toute modification passe par le comité technique.

## Règles crypto

- Bibliothèques auditées uniquement
- Pas de « crypto maison »
- Toute PR crypto est relue par l’autre membre du pôle Protocole et sécurité
- La clé privée d’administration n’est **jamais** dans le dépôt
