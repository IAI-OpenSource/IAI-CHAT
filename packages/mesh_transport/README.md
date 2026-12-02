# mesh_transport

Routage d’IAI-CHAT, en Dart pur. L’app ne parle qu’à `MessageRouter`.

**Pôle :** Radio et mesh.

## Contenu

- `MeshTransport` — interface commune à tous les transports
- `MessageRouter` — Bluetooth direct → multi-sauts → Internet, avec `ack`, délais et dédoublonnage
- Relais multi-sauts — `ttl`, anti-doublons, limite de débit
- `LanTransport` + `LanHub` — simulateur en mémoire pour les tests, sans radio

Les implémentations réelles vivent ailleurs : `packages/ble_radio` (Bluetooth natif) et `packages/relay_client` (Internet). Ce package n’a aucune dépendance native : il se teste avec `dart test` et compile pour le web.

## Critères

- Sur le simulateur : A atteint C par B, avec perte de paquets, sans doublon.
- Sur trois téléphones en chaîne : la même chose, Wi-Fi coupé.
