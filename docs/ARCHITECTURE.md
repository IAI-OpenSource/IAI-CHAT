# Architecture IAI-CHAT

Voir aussi le [cahier des charges](CAHIER_DES_CHARGES.md).

## Vue d’ensemble

```
 apps/iai_chat (Flutter)          apps/backoffice (Flutter web)
          │                                 │
          ▼                                 ▼
     MessageRouter                   services/api (Python)
      │                                     ▲
      ├─ BluetoothTransport ── ble_radio (Kotlin / Swift)
      │    Bluetooth direct + multi-sauts   │
      └─ RelayTransport ───── relay_client ─┘
           Internet via le serveur

 core_protocol (paquets)   crypto_engine (E2EE, signatures)   mesh_transport (routeur, Dart pur)
```

## Chemin d’un message privé

1. Bluetooth direct, si le destinataire est à portée.
2. Bluetooth multi-sauts : les téléphones voisins retransmettent (`ttl`, sans doublon).
3. Internet via le serveur, si aucun `ack` n’est revenu dans le délai.

Chaque message a un identifiant unique. Si un message arrive par deux chemins, le destinataire n’en affiche qu’un.

## Chat général

Une seule salle, publique, aux messages signés. Un message part sur le mesh et, si le téléphone a Internet, vers le serveur. Chaque app fusionne les deux flux et dédoublonne. Un téléphone connecté remonte au serveur les messages publics entendus sur le mesh.

## Fichiers

Un fichier complet passe en Bluetooth direct ou par Internet. Le multi-sauts ne transporte que le texte, les lieux, les accusés, les directives et les vignettes.

## Contrats (gelés à la fin du lot L0)

### Packet (`core_protocol`)

Champs prévus :

| Champ | Rôle |
|-------|------|
| `version` | Version du protocole |
| `type` | hello / presence / chat / private / ack / file_meta / file_chunk / location / admin / report |
| `messageId` | Identifiant unique, pour dédoublonner entre les chemins |
| `senderId` | Identité courte de l’émetteur |
| `recipientId` | Destinataire, ou broadcast pour le chat général |
| `seq` | Numéro de séquence |
| `ttl` | Hops restants |
| `payload` | Données (déjà chiffrées pour un message privé) |
| `signature` | Signature Ed25519 (bytes) |

`location` ne porte qu’un identifiant de lieu IAI. `admin` porte des directives signées par la clé d’administration (bannissement, mise à jour des lieux).

### CryptoEngine (`crypto_engine`)

- Génération de paire de clés
- Chiffrement / déchiffrement de payload
- Signature / vérification (utilisateur et clé admin)
- Empreinte courte pour vérif face-à-face

### MeshTransport (`mesh_transport`)

Interface unique de transport, en Dart pur. Implémentations :

- `BluetoothTransport` (`packages/ble_radio`) — plugin natif : découverte, envoi, réception de trames
- `RelayTransport` (`packages/relay_client`) — passe par le serveur quand le Bluetooth n’aboutit pas
- `LanTransport` — simulateur en mémoire pour les tests sans radio, pas un mode du produit

### MessageRouter

Choisit le chemin, attend les `ack`, bascule de Bluetooth direct à multi-sauts puis à Internet, dédoublonne.

## Serveur et backoffice

- `services/api` (Python) : relais de messages chiffrés avec expiration, annuaire des clés publiques, canal public, notifications push, distribution des directives. Il ne lit que l’en-tête d’un paquet.
- `apps/backoffice` (Flutter web) : modération (signalements, sanctions, journal) et gestion des lieux de l’établissement.

Tout ce que l’admin publie est une directive **signée** par la clé d’administration, sur le poste de l’admin. L’app vérifie la signature, que la directive vienne d’Internet ou d’un relais Bluetooth.

## Principes

- L’app et la crypto parlent à `MessageRouter` et `CryptoEngine`, jamais à la radio ni au réseau directement.
- Le contenu des messages privés n’est jamais lisible par un relais ni par le serveur.
- Un lot est fini quand son critère passe sur de vrais téléphones.
