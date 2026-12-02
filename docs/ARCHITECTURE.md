# Architecture IAI-CHAT

Voir aussi le [cahier des charges](CAHIER_DES_CHARGES.md).

## Vue d’ensemble

```
 apps/iai_chat (mobile)        apps/backoffice (admin web)
          │                              │
          │                              ▼
          │                       services/api (serveur)
          │                              ▲
          ▼                              │
     MessageRouter ──────────────────────┘
      ├─ MeshTransport  : Bluetooth direct + multi-sauts
      └─ RelayTransport : Internet via le serveur
          │
 ┌────────┼───────────────┐
 ▼        ▼               ▼
core_protocol  crypto_engine  mesh_transport
(paquets)      (E2EE, signatures)  (Bluetooth)
```

## Chemin d’un message privé

1. Bluetooth direct, si le destinataire est à portée.
2. Bluetooth multi-sauts : les téléphones voisins retransmettent (`ttl`, sans doublon).
3. Internet via le serveur, si aucun `ack` n’est revenu dans le délai.

Chaque message a un identifiant unique. Si un message arrive par deux chemins, le destinataire n’en affiche qu’un.

Le chat général suit le même acheminement, sans chiffrement de contenu. Les messages sont signés.

## Contrats (semaine 1)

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

Interface unique de transport. Implémentations :

- **Bluetooth** — découverte, envoi, réception, relais multi-sauts
- **Relay (Internet)** — passe par le serveur quand le Bluetooth n’aboutit pas
- `LanTransport` — double en mémoire pour les tests sans radio, pas un mode du produit

### MessageRouter

Choisit le chemin, attend les `ack`, bascule de Bluetooth direct à multi-sauts puis à Internet, dédoublonne.

## Serveur et backoffice

- `services/api` : relais de messages chiffrés avec expiration, annuaire des clés publiques, notifications push, données des lieux et de la modération.
- `apps/backoffice` : modération (signalements, sanctions, journal) et gestion des lieux de l’établissement.

Tout ce que l’admin publie est **signé** par la clé d’administration. L’app vérifie la signature, que l’info vienne d’Internet ou d’un relais Bluetooth.

## Principes

- L’app et la crypto parlent à `MessageRouter` et `CryptoEngine`, jamais à la radio ni au réseau directement.
- Le contenu des messages privés n’est jamais lisible par un relais ni par le serveur.
- Un lot est fini quand son critère passe sur de vrais téléphones.
