# IAI-CHAT

Messagerie chiffrée du club de programmation **IAI Open Source**.

Inspiration : [Bitchat](https://github.com/permissionlesstech) — le **Bluetooth** d’abord, les données mobiles en repli.

## Ce que fait IAI-CHAT

- **Chat général** ouvert à tous
- **Messages privés** chiffrés de bout en bout
- **Fichiers et images**
- **Lieux IAI** (carte de l’établissement, gérée par les admins)
- **Chemin d’un message privé :** Bluetooth direct → relais par les téléphones voisins → Internet si rien d’autre n’aboutit
- **Backoffice** web : modération et gestion des lieux

Cahier des charges complet : [docs/CAHIER_DES_CHARGES.md](docs/CAHIER_DES_CHARGES.md).

## Structure du monorepo

```
IAI-CHAT/
├── apps/
│   └── iai_chat/          # App mobile Flutter
├── packages/
│   ├── core_protocol/     # Paquets, IDs, TTL — NOYAU
│   ├── crypto_engine/     # E2EE, signatures — NOYAU
│   └── mesh_transport/    # Bluetooth, routage — NOYAU
└── docs/                  # Cahier des charges, architecture, process
```

À venir (équipe Boris) : `services/api` (serveur) et `apps/backoffice` (interface admin web).

**Règle d’or :** 4 à 6 personnes max touchent le noyau (`packages/*`).  
Les autres travaillent sur l’app, l’API, le backoffice, les tests terrain et la démo.

## Stack

| Couche | Techno |
|--------|--------|
| App | Flutter (Android + iOS) |
| Packages partagés | Dart |
| Crypto | libs auditées (ex. `cryptography` / libsodium) — **jamais** d’algo maison |
| Transport | Bluetooth (direct + multi-sauts) puis Internet via le serveur, derrière `MeshTransport` |
| Serveur / backoffice | À choisir par l’équipe API (voir le cahier des charges, §10) |

## Démarrage rapide

```bash
# Prérequis : Flutter SDK installé (flutter doctor)
cd apps/iai_chat
flutter pub get
flutter run
```

Packages purs Dart :

```bash
cd packages/core_protocol && dart pub get && dart test
```

## Équipes

Voir [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT — voir [LICENSE](LICENSE).
