# Cahier des charges — IAI-CHAT

Messagerie du club **IAI Open Source**, pour le campus et tous ceux qui installent l’app.
Inspiration : Bitchat. Le **Bluetooth** est le premier chemin. Les données mobiles et le Wi-Fi sont un repli quand aucun chemin Bluetooth n’existe.

Ce document fixe le produit, le périmètre, les contrats entre équipes et l’organisation.
Il complète [ARCHITECTURE.md](ARCHITECTURE.md) et [CONTRIBUTING.md](CONTRIBUTING.md).

## 1. Produit

Une app mobile (Android, puis iOS) avec :

1. **Un chat général**, ouvert à tous ceux qui ont l’app.
2. **Des messages privés** entre deux personnes, chiffrés de bout en bout.
3. **Des fichiers et des images**, dans le chat général comme en privé.
4. **Des lieux IAI**. On envoie « je suis à la salle X » ou « rendez-vous à tel endroit ». La carte et les lieux sont ceux d’IAI, pas du GPS.
5. **Un backoffice** web pour l’équipe admin : modération et gestion des lieux.

### Règle de chemin d’un message

Pour un message privé, l’app essaie dans cet ordre :

1. **Bluetooth direct**, si le destinataire est à portée.
2. **Bluetooth multi-sauts** : le message passe par les téléphones qui ont le Bluetooth allumé jusqu’au destinataire.
3. **Internet** (données mobiles ou Wi-Fi) via le serveur, si aucun chemin Bluetooth n’a abouti dans un délai donné.

Le message part chiffré avant de quitter le téléphone. Aucun relais Bluetooth ni le serveur ne lit le contenu.

Le chat général suit le même principe, sans chiffrement de contenu : il est public. Les messages sont **signés**, donc attribuables.

## 2. Périmètre

### Dans le périmètre

- Chat général, messages privés, fichiers, images, lieux IAI.
- Transport Bluetooth direct et multi-sauts, repli Internet via un serveur.
- Application mobile Flutter.
- Serveur (API) : relais chiffré, annuaire des clés, notifications push, données des lieux.
- Backoffice web : modération et gestion des lieux.

### Hors périmètre (pour l’instant)

- Appels audio ou vidéo.
- GPS, cartes tierces, partage de position en direct.
- Comptes par e-mail ou téléphone. L’identité est une clé générée sur l’appareil.
- Toute crypto inventée par l’équipe.

## 3. Exigences fonctionnelles

### Messagerie

| Id | Exigence |
|----|----------|
| F1 | Découvrir les pairs Bluetooth à portée et afficher leur identité courte. |
| F2 | Chat général : écrire, lire, voir l’auteur (signé). |
| F3 | Message privé chiffré de bout en bout. |
| F4 | Accusé de réception (`ack`). Sans `ack` dans le délai, bascule vers le chemin suivant. |
| F5 | Le même message reçu par deux chemins ne s’affiche qu’une fois. |
| F6 | Relayer pour les autres : tout téléphone actif retransmet les paquets (`ttl`, sans doublon). |
| F7 | Afficher l’état de chaque message : en cours, livré, passé par Internet, échec. |

### Fichiers et images

| Id | Exigence |
|----|----------|
| F8 | Envoyer une image : compression et miniature avant envoi. |
| F9 | Envoyer un fichier : découpé en fragments, reprise en cas de coupure, vérification d’intégrité. |
| F10 | Une taille maximale par fichier est définie selon le chemin. Au-delà, l’app propose l’envoi par Internet. Le Bluetooth est lent, et l’UI le dit (progression, durée estimée). |

### Lieux IAI

| Id | Exigence |
|----|----------|
| F11 | Le message « lieu » ne transporte qu’un **identifiant de lieu** (quelques octets). |
| F12 | L’app embarque la carte et la liste des lieux, utilisables hors ligne. |
| F13 | Quand IAI déménage ou réorganise ses locaux, l’admin met à jour la carte et les lieux, et les apps se mettent à jour (voir §4). |

### Backoffice admin

| Id | Exigence |
|----|----------|
| F14 | Connexion sécurisée des admins, avec rôles (modérateur, administrateur). |
| F15 | Voir les signalements, les messages et les identités concernées. |
| F16 | Sanctionner : avertir, mettre en sourdine, bannir une identité, retirer un message. |
| F17 | Créer, modifier, déplacer, supprimer des lieux et la carte de l’établissement. |
| F18 | Journal des actions admin, non modifiable. |

### Modération côté app

| Id | Exigence |
|----|----------|
| F19 | Bouton **signaler** sur tout message. |
| F20 | Limite de débit par identité : un expéditeur qui inonde le mesh est ralenti puis ignoré. |
| F21 | Liste de bannissement signée par l’admin : l’app refuse et ne relaie plus les identités bannies. |

## 4. Modèle de confiance et de mise à jour

Une identité est une paire de clés (Ed25519) créée sur le téléphone. Aucun serveur ne la crée.

**Clé d’administration.** IAI possède une clé de signature admin. Son équivalent public est embarqué dans l’app. Tout ce qui vient de l’admin est signé :

- la liste de bannissement,
- les mises à jour de la carte et des lieux.

Conséquence : l’info admin peut voyager par **Internet ou par le mesh Bluetooth**, y compris via des téléphones inconnus, sans qu’un tiers puisse la forger. L’app vérifie la signature avant d’appliquer. Le serveur ne peut pas non plus la falsifier sans la clé admin.

**Ce que le serveur voit.** Des octets chiffrés, plus des métadonnées (identités, heures). Pas le contenu des messages privés. Le contenu du chat général est public par nature.

**Annuaire.** Le serveur associe une identité à sa clé publique et à son jeton de notification, pour livrer un message privé quand le Bluetooth échoue.

**Limite assumée.** Un banni qui n’a jamais d’Internet peut continuer à écrire dans le mesh tant que ses voisins n’ont pas reçu la liste signée. La liste se propage dès que n’importe quel téléphone voisin a une connexion.

## 5. Exigences non fonctionnelles

| Id | Exigence |
|----|----------|
| N1 | Les messages privés quittent l’appareil déjà chiffrés. Relais et serveur ne voient pas le clair. |
| N2 | Tous les paquets sont signés (Ed25519). Les bibliothèques crypto sont auditées, jamais maison. |
| N3 | Le format de paquet est versionné. Android et iOS parlent le même format dès le départ. |
| N4 | L’app utilise `MeshTransport` et `CryptoEngine`, jamais la radio ni le réseau en direct. |
| N5 | `packages/*` reste compilable et testé à chaque merge. Les tests sans radio utilisent un double en mémoire. |
| N6 | « Solide » veut dire : testé sur de vrais téléphones, y compris trois ou plus en chaîne, avant d’être déclaré fini. |
| N7 | La batterie compte : le scan et la retransmission ont un budget mesuré, pas un réglage au hasard. |
| N8 | Le serveur est stateless côté contenu : il garde les messages chiffrés le temps de la livraison, avec expiration. |

## 6. Architecture et contrats

```
apps/iai_chat           app mobile (Flutter)
apps/backoffice         interface admin (web)
services/api            serveur : relais chiffré, annuaire, push, lieux
        │
        ▼
MessageRouter           choisit le chemin : BLE direct → mesh → Internet
├── MeshTransport       Bluetooth (direct + multi-sauts)
└── RelayTransport      Internet via le serveur
CryptoEngine            clés, chiffrement, signature, empreinte
Packet                  format, types, ids, ttl
```

- `MeshTransport` reste l’interface commune. Le Bluetooth et Internet en sont deux implémentations. Un routeur au-dessus choisit, gère les `ack`, les délais et les doublons.
- Types de paquets à prévoir dans `core_protocol` : `hello`, `presence`, `chat` (général), `private`, `ack`, `file_chunk`, `file_meta`, `location`, `admin` (directives signées : bannissement, lieux), `report`.
- Un identifiant de message unique par paquet sert à dédoublonner entre les chemins.
- Règle de gel : après la semaine 1, toute modification de ces interfaces est annoncée en PR et acceptée par le référent cœur **et** par Boris.

## 7. Organisation

### Équipe Cœur

**Ali, Isaac, Josué, Benito, Freeze.** Cinq personnes. Plafond du dépôt : 4 à 6. Seuls à merger dans `packages/*`.

| Pôle | Dossier | Taille | Responsabilité |
|------|---------|--------|----------------|
| Protocole | `packages/core_protocol` | 1 | Format, types de paquets, fragmentation, versions, id de message |
| Crypto | `packages/crypto_engine` | 2 | Clés, chiffrement, signatures (utilisateur et admin), empreintes. Review à deux |
| Transport | `packages/mesh_transport` | 2 | Bluetooth direct et multi-sauts, routage, `ttl`, anti-doublons, `MessageRouter` |

Le transport est le point le plus risqué du projet : deux personnes dessus dès le premier jour. Un **référent cœur** parmi les cinq est l’interlocuteur de Boris.

### Équipe Interface et API — lead : Boris

Boris porte l’app, le serveur et le backoffice. Le périmètre est large : il nomme **au moins deux adjoints, trois si possible**, avec un périmètre écrit pour chacun.

| Adjoint | Périmètre |
|---------|-----------|
| Interface mobile | Maquettes puis écrans : chat général, privé, fichiers, images, lieux, états de livraison, signalement. Android d’abord, iOS ensuite |
| API et serveur | Relais chiffré, annuaire, notifications push, API des lieux et de la modération. Mise à jour signée des lieux |
| Backoffice | Interface admin web : modération, journal, gestion des lieux et de la carte |

Les maquettes servent les trois surfaces : app mobile, backoffice, et la carte des lieux. Le client mobile reste Flutter. Le backoffice est une application web : c’est le bon endroit pour une interface web, pas pour le chat.

### Mission démo et terrain

Boris est responsable de la démo. Chaque équipe y détache une personne. Les essais se font sur de vrais téléphones, en chaîne, avec Wi-Fi et données coupés, puis avec Internet seul.

## 8. Règles de travail

1. Branche `feature/<equipe>-<sujet>` depuis `main`. Une PR = une intention.
2. Tests verts avant review.
3. PR crypto : deux reviews du pôle crypto. La clé privée admin n’est jamais dans le dépôt.
4. PR transport : test décrit sur au moins deux téléphones, trois pour le multi-sauts.
5. PR serveur : pas de journal ni de stockage du clair des messages privés.
6. L’app ne parle pas à la radio, au réseau ni au chiffrement hors des contrats du §6.

## 9. Livrables par lot

On livre par lots. Un lot est fini quand son critère d’acceptation passe sur de vrais téléphones.

| Lot | Contenu | Critère d’acceptation |
|-----|---------|-----------------------|
| L0 | Contrats gelés, `CryptoEngine` réel, format `Packet` complet, maquettes, page « pile Bluetooth » du pôle transport | `dart test` vert, maquettes validées |
| L1 | Chat général et privé en Bluetooth direct, identité, `ack` | Deux téléphones, Wi-Fi et données coupés |
| L2 | Multi-sauts : relais, `ttl`, anti-doublons, limite de débit | Trois téléphones en chaîne, A et C hors portée direct |
| L3 | Lieux IAI : carte embarquée, message « lieu » | Un lieu envoyé et affiché hors ligne |
| L4 | Serveur, annuaire, repli Internet, notifications, routeur de chemins | Pas de Bluetooth utilisable : le message arrive par Internet, une seule copie affichée |
| L5 | Fichiers et images : fragments, reprise, intégrité, repli Internet pour les gros | Image de 200 Ko en direct et en multi-sauts, gros fichier par Internet |
| L6 | Backoffice : modération, bannissement signé, journal, gestion des lieux | Ban poussé par Internet puis propagé par le mesh ; un lieu déplacé apparaît dans les apps |
| L7 | iOS sur le même format et les mêmes contrats | Android et iOS échangent un message, Wi-Fi coupé |

Le chat général et le Bluetooth direct viennent d’abord parce que tout le reste en dépend. Un lot ne démarre pas sur un contrat flou du lot précédent.

## 10. Décisions à trancher cette semaine

1. **Référent cœur** parmi Ali, Isaac, Josué, Benito, Freeze.
2. **Répartition des pôles** du cœur.
3. **Adjoints de Boris** : interface mobile, API, backoffice.
4. **Pile Bluetooth.** Le pôle transport rend une page : lib retenue, qui annonce et qui scanne, comment deux Android s’échangent un paquet, ce qui reste ouvert pour iOS. Le mode périphérique (annoncer sa présence) est moins bien couvert que le scan côté Flutter : il faudra sans doute du code natif.
5. **Pile serveur et backoffice** : choisie par Boris et ses adjoints, en une page, avant L4.
6. **Gestion de la clé admin** : qui la détient, où elle est stockée, comment on la renouvelle.
7. **Règles du chat général** : charte d’usage, durée de conservation des messages sur le serveur, motifs de sanction.

## 11. Risques

| Risque | Parade |
|--------|--------|
| Le multi-sauts Bluetooth est le point le plus dur | Deux personnes dessus, essais à trois téléphones dès L2 |
| iOS limite le Bluetooth en arrière-plan | Format unique dès L0, iOS en L7, limites décrites aux utilisateurs |
| Le périmètre est vaste pour une équipe d’étudiants | Lots ordonnés par dépendance, « fini » = testé sur téléphones |
| Spam dans un chat ouvert à tous | Limite de débit, signalement, bannissement signé, backoffice |
| Banni sans Internet qui continue à écrire | Propagation de la liste signée par le mesh, délai documenté |
| Un fichier bloque le mesh | Taille maximale, fragments, priorité aux messages courts |
| Le serveur voit trop de choses | Messages privés chiffrés, métadonnées minimales, expiration |
| Clé admin perdue ou volée | Procédure de renouvellement écrite avant L6 |
| Boris est le goulot des trois surfaces | Trois adjoints nommés, périmètres écrits |
| Batterie qui se vide | Budget de scan mesuré et réglé dès L2 |
