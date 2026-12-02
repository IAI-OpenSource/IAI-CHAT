# mesh_transport

Transport d’IAI-CHAT. L’app ne parle qu’à `MeshTransport` et au routeur.

**Équipe :** noyau transport (2 personnes).

## Contenu

- `MeshTransport` — interface commune
- Implémentation Bluetooth — découverte, envoi, réception, relais multi-sauts (`ttl`, anti-doublons)
- `MessageRouter` — Bluetooth direct → multi-sauts → Internet, avec `ack` et délais
- `LanTransport` + `LanHub` — double en mémoire pour les tests, sans radio

## Critères

- Deux téléphones s’échangent un `Packet` en Bluetooth, Wi-Fi coupé.
- Trois téléphones en chaîne : A atteint C par B.
