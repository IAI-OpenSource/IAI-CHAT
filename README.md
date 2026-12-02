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
│   └── iai_chat/          # App Flutter — pôle App
├── packages/
│   ├── core_protocol/     # Paquets, fragments — pôle Protocole et sécurité
│   ├── crypto_engine/     # E2EE, signatures — pôle Protocole et sécurité
│   └── mesh_transport/    # Routeur, relais, simulateur — pôle Radio et mesh
└── docs/                  # Cahier des charges, répartition, architecture
```

À venir : `packages/ble_radio` (plugin Bluetooth natif), `packages/relay_client` (client Dart du serveur), `services/api` (serveur Python), `apps/backoffice` (admin, Flutter web).

**Règle d’or :** chaque dossier a un pôle propriétaire. On n’y merge pas sans la review de ce pôle.

## Stack

| Couche | Techno |
|--------|--------|
| App | Flutter : Android, iOS, et PWA en mode Internet seul (pas de Bluetooth dans un navigateur) |
| Packages partagés | Dart |
| Crypto | libs auditées (ex. `cryptography` / libsodium) — **jamais** d’algo maison |
| Transport | Bluetooth (direct + multi-sauts) puis Internet via le serveur, derrière `MeshTransport` |
| Radio | Plugin natif : Kotlin (Android), Swift (iOS) |
| Serveur | Python (recommandation : FastAPI, PostgreSQL, WebSocket ; à confirmer par le pôle serveur) |
| Backoffice | Flutter web |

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

Cinq pôles : Protocole et sécurité, Radio et mesh, App, Serveur et admin, Qualité et terrain.
Voir [docs/REPARTITION_EQUIPES.md](docs/REPARTITION_EQUIPES.md) et [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT — voir [LICENSE](LICENSE).
