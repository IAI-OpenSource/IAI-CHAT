# Cahier des charges — IAI-CHAT

Messagerie du club **IAI Open Source**, pour le campus et tous ceux qui installent l’app.
Inspiration : Bitchat. Le **Bluetooth** est le premier chemin. Les données mobiles et le Wi-Fi sont un repli quand aucun chemin Bluetooth n’existe.

Ce document fixe le produit, le périmètre, les contrats entre pôles et l’organisation.
Il complète [ARCHITECTURE.md](ARCHITECTURE.md), [REPARTITION_EQUIPES.md](REPARTITION_EQUIPES.md) et [CONTRIBUTING.md](CONTRIBUTING.md).

## 1. Produit

Une app (Android d’abord, puis iOS, puis une version web limitée) avec :

1. **Un chat général**, ouvert à tous ceux qui ont l’app.
2. **Des messages privés** entre deux personnes, chiffrés de bout en bout.
3. **Des fichiers et des images**, dans le chat général comme en privé.
4. **Des lieux IAI**. On envoie « je suis à la salle X » ou « rendez-vous à tel endroit ». La carte et les lieux sont ceux d’IAI, pas du GPS.
5. **Un backoffice** web pour l’équipe admin : modération et gestion des lieux.

Il n’y a pas de compte. Une identité est une clé créée sur le téléphone, plus un pseudo choisi. Comme un pseudo peut être copié, l’app affiche toujours une **empreinte courte** de la clé à côté.

### Chemin d’un message privé

L’app essaie dans cet ordre :

1. **Bluetooth direct**, si le destinataire est à portée.
2. **Bluetooth multi-sauts** : le message passe par les téléphones qui ont le Bluetooth allumé jusqu’au destinataire.
3. **Internet** (données mobiles ou Wi-Fi) via le serveur, si aucun chemin Bluetooth n’a abouti dans un délai donné.

Le message part chiffré avant de quitter le téléphone. Aucun relais Bluetooth ni le serveur ne lit le contenu.

### Chat général : une seule salle, deux chemins

Le chat général est public : son contenu n’est pas chiffré, mais chaque message est **signé**, donc attribuable.

Un message public part sur le mesh Bluetooth et, si le téléphone a Internet, vers le serveur. Chaque app fusionne les deux flux et écarte les doublons.

Un téléphone connecté sert de **passerelle** : il remonte au serveur les messages publics qu’il entend sur le mesh. La redescente du serveur vers le mesh est limitée en débit, et se règle après mesure du trafic réel (lot L4).

## 2. Périmètre

### Dans le périmètre

- Chat général, messages privés, fichiers, images, lieux IAI.
- Transport Bluetooth direct et multi-sauts, repli Internet via un serveur.
- Application Flutter : Android, iOS, et une version web installable (PWA) **en mode Internet seul** (voir §4 bis).
- Serveur : relais chiffré, annuaire des clés, canal public, notifications push, directives admin.
- Backoffice web : modération et gestion des lieux.

### Hors périmètre (pour l’instant)

- Appels audio ou vidéo.
- GPS, cartes tierces, partage de position en direct.
- Comptes par e-mail ou téléphone.
- Toute crypto inventée par l’équipe.

## 3. Exigences fonctionnelles

### Messagerie

| Id | Exigence |
|----|----------|
| F1 | Identité : clé créée sur l’appareil, pseudo choisi, empreinte courte affichée avec le pseudo. |
| F2 | Découvrir les pairs Bluetooth à portée et les afficher. |
| F3 | Chat général : une seule salle, messages signés, reçus par le mesh et par Internet, fusionnés sans doublon. |
| F4 | Message privé chiffré de bout en bout. |
| F5 | Accusé de réception (`ack`). Sans `ack` dans le délai, bascule vers le chemin suivant. |
| F6 | Le même message reçu par deux chemins ne s’affiche qu’une fois. |
| F7 | Relayer pour les autres : tout téléphone actif retransmet les paquets (`ttl`, sans doublon). |
| F8 | Passerelle : un téléphone connecté remonte au serveur les messages publics entendus sur le mesh. |
| F9 | Afficher l’état de chaque message : en cours, livré, passé par Internet, échec. |

### Fichiers et images

| Id | Exigence |
|----|----------|
| F10 | Image : compression, miniature, suppression des métadonnées (EXIF, position de la photo) avant envoi. |
| F11 | Fichier : découpé en fragments, reprise en cas de coupure, vérification d’intégrité. |
| F12 | Un fichier complet passe en **Bluetooth direct** ou par **Internet**. Le multi-sauts ne transporte que le texte, les lieux, les accusés, les directives et les vignettes : relayer un fichier entier saturerait la radio de tous les téléphones voisins. Les tailles maximales sont fixées d’après les mesures radio. L’UI affiche la progression et la durée estimée. |

### Lieux IAI

| Id | Exigence |
|----|----------|
| F13 | Le message « lieu » ne transporte qu’un **identifiant de lieu** (quelques octets). |
| F14 | L’app embarque la carte, utilisable hors ligne : un plan de l’établissement en image, et des lieux placés dessus (identifiant stable, nom, position sur le plan). |
| F15 | Le jeu de lieux est **versionné et signé** par l’admin. Celui embarqué dans l’app est la version 1. Quand IAI déménage ou réorganise ses locaux, l’admin publie une nouvelle version et les apps se mettent à jour (voir §4). |

### Backoffice admin

| Id | Exigence |
|----|----------|
| F16 | Connexion sécurisée des admins, avec rôles (modérateur, administrateur). |
| F17 | Voir les signalements, les messages et les identités concernées. |
| F18 | Sanctionner : avertir, mettre en sourdine, bannir une identité, retirer un message. |
| F19 | Créer, modifier, déplacer, supprimer des lieux et le plan de l’établissement. |
| F20 | Journal des actions admin, non modifiable. |

### Modération côté app

| Id | Exigence |
|----|----------|
| F21 | Bouton **signaler** sur tout message. |
| F22 | Limite de débit par identité : un expéditeur qui inonde le mesh est ralenti puis ignoré. |
| F23 | Liste de bannissement signée par l’admin : l’app refuse et ne relaie plus les identités bannies. |

## 4. Modèle de confiance et de mise à jour

Une identité est une paire de clés (Ed25519) créée sur le téléphone. Aucun serveur ne la crée.

**Clé d’administration.** IAI possède une clé de signature admin. Son équivalent public est embarqué dans l’app. Tout ce qui vient de l’admin est une **directive signée** :

- la liste de bannissement,
- les mises à jour du plan et des lieux.

Chaque directive porte un numéro de version et une date d’expiration. L’app n’accepte qu’une version plus récente que la sienne : rejouer une ancienne liste ne marche pas.

Conséquence : une directive peut voyager par **Internet ou par le mesh Bluetooth**, y compris via des téléphones inconnus, sans qu’un tiers puisse la forger. Le serveur ne peut pas non plus la falsifier.

**Où se fait la signature.** La clé privée admin reste sur le poste de l’administrateur. Le backoffice prépare la directive, l’admin la signe localement, le serveur ne reçoit que le résultat signé. La clé n’est ni dans le dépôt ni sur le serveur.

**Ce que le serveur voit.** Des octets chiffrés, plus des métadonnées (identités, heures). Pas le contenu des messages privés. Le contenu du chat général est public par nature.

**Annuaire.** Le serveur associe une identité à sa clé publique et à son jeton de notification, pour livrer un message privé quand le Bluetooth échoue.

**Limite assumée.** Un banni qui n’a jamais d’Internet peut continuer à écrire dans le mesh tant que ses voisins n’ont pas reçu la liste signée. La liste se propage dès que n’importe quel téléphone voisin a une connexion.

## 4 bis. Version web (PWA)

Le même code Flutter est compilé pour le web et installable comme une PWA. Elle fonctionne **en mode Internet seul** :

| Ce qu’elle fait | Ce qu’elle ne fait pas |
|-----------------|------------------------|
| Chat général, messages privés, fichiers, images, lieux, via le serveur | Découvrir des pairs en Bluetooth |
| Chiffrement de bout en bout, comme l’app mobile | Relayer les messages des autres : un navigateur ne peut pas être un nœud du mesh |
| Notifications, dans la mesure où le navigateur le permet | Recevoir quand l’onglet est fermé, sur tous les appareils |

Pourquoi pas de Bluetooth : le navigateur ne peut pas annoncer sa présence ni tourner en arrière-plan, et iOS Safari n’expose pas le Bluetooth aux pages web.

Conséquences à traiter :

1. **Une seule base de code, deux modes.** Le web n’utilise que `RelayTransport` (Internet). L’UI ne change pas ; seule l’implémentation injectée au démarrage change selon la plateforme.
2. **Les packages Dart du cœur compilent pour le web** : pas de `dart:io`, pas de dépendance native. La CI le vérifie.
3. **Le code Bluetooth natif vit dans un plugin séparé** (`packages/ble_radio`), pour ne pas casser la compilation web.
4. **Identité.** Les clés d’un navigateur sont moins bien protégées que celles d’un téléphone. Une personne qui utilise la PWA et son téléphone a deux identités, sauf si on ajoute un transfert de clé par QR. Décision à prendre avant L9.
5. **Délai de bascule.** L’annuaire du serveur indique si un destinataire est « web seul ». L’expéditeur envoie alors directement par Internet, sans attendre le délai d’accusé.

La PWA est le dernier lot. La démo ne dépend pas d’elle.

## 5. Exigences non fonctionnelles

| Id | Exigence |
|----|----------|
| N1 | Les messages privés quittent l’appareil déjà chiffrés. Relais et serveur ne voient pas le clair. |
| N2 | Tous les paquets sont signés (Ed25519). Les bibliothèques crypto sont auditées, jamais maison. |
| N3 | Le format de paquet est versionné. Android, iOS et le serveur Python lisent le même format, vérifié par des vecteurs de test communs. |
| N4 | L’app utilise `MessageRouter` et `CryptoEngine`, jamais la radio ni le réseau en direct. |
| N5 | `packages/*` reste compilable et testé à chaque merge. Les tests sans radio utilisent un simulateur en mémoire. |
| N6 | « Solide » veut dire : rejoué sur de vrais téléphones par quelqu’un qui ne l’a pas écrit, y compris trois ou plus en chaîne, avant d’être déclaré fini. |
| N7 | La batterie compte : le scan et la retransmission ont un budget mesuré, pas un réglage au hasard. |
| N8 | Le serveur garde les messages chiffrés le temps de la livraison, avec expiration. Il ne journalise jamais de clair. |

## 6. Architecture et contrats

```
apps/iai_chat          app Flutter : Android, iOS, web
apps/backoffice        admin, Flutter web
services/api           serveur Python : relais chiffré, annuaire, canal public, push, directives

packages/
  core_protocol        format de paquet, fragments, vecteurs de test
  crypto_engine        clés, chiffrement, signatures, directives admin
  mesh_transport       MeshTransport, MessageRouter, relais, simulateur (Dart pur)
  ble_radio            plugin natif : Kotlin (Android), Swift (iOS)
  relay_client         RelayTransport : client Dart du serveur
```

```
app ──► MessageRouter ──► MeshTransport
            │               ├── BluetoothTransport (ble_radio)   direct + multi-sauts
            │               └── RelayTransport (relay_client)    Internet via le serveur
            └──► CryptoEngine, Packet
```

Choix techniques :

- **Flutter** pour toute l’interface : une base de code pour Android, iOS, la PWA et le backoffice.
- **La radio est écrite en natif** (Kotlin, puis Swift), dans un plugin qui n’échange que des trames brutes avec Dart. Chaque téléphone doit scanner et annoncer en même temps ; les plugins Flutter couvrent mal l’annonce. `mesh_transport` reste en Dart pur : il se teste sans téléphone et compile pour le web.
- **Le serveur est en Python.** Il ne lit que l’en-tête d’un paquet et ne vérifie que des signatures Ed25519. Recommandation : FastAPI, PostgreSQL, WebSocket pour le temps réel, FCM pour les notifications, PyNaCl pour les signatures. Le lead serveur confirme en une page pendant L0.
- **Le backoffice est en Flutter web.** Il réutilise le système de design et les packages Dart pour construire et signer les directives sur le poste de l’admin.
- **Le pôle serveur écrit aussi `relay_client`**, le client Dart de sa propre API.
- Types de paquets : `hello`, `presence`, `chat` (général), `private`, `ack`, `file_meta`, `file_chunk`, `location`, `admin`, `report`.
- Un identifiant unique par message sert à dédoublonner entre les chemins.

**Règle de gel.** À la fin de L0, les interfaces publiques (`Packet`, `CryptoEngine`, `MeshTransport`, contrat d’API) sont gelées. Toute modification passe par le comité technique.

## 7. Organisation

Onze personnes, en quatre pôles. Un pôle = un métier, un lead, des dossiers. Le détail par personne est dans [REPARTITION_EQUIPES.md](REPARTITION_EQUIPES.md).

| Pôle | Qui | Possède |
|------|-----|---------|
| Protocole et sécurité | Ali (lead), Josué | `core_protocol`, `crypto_engine` |
| Radio et mesh | Freeze (lead), Benito, Isaac ; une personne iOS si le matériel existe | `mesh_transport`, `ble_radio` |
| App | Boris (lead et designer), Isaac | `apps/iai_chat`, maquettes, système de design |
| Serveur et admin | Isaac (lead), Olivier, Mawaki, Phanuel, Beni, Renel | `services/api`, `relay_client`, `apps/backoffice` |

La QA n’a pas de titulaire. En attendant, chaque lot est rejoué par un membre d’un autre pôle que celui qui l’a écrit, désigné par le chef de projet.

**Pilotage.**

- Le **chef de projet** est Isaac. Il fixe l’ordre des lots, tient le calendrier, arbitre entre les leads, pourvoit les postes et obtient le matériel (téléphones, Mac, hébergement). Il ne tranche pas les choix techniques à l’intérieur d’un pôle.
- Un **comité technique** réunit chaque semaine les leads et le chef de projet. Il possède les contrats et le journal des décisions.

Chaque lead décide dans son pôle. Personne ne dirige deux pôles. Isaac est le seul à travailler dans plusieurs : il dirige le serveur, tient dans le mesh le chemin Internet (`relay_client`, passerelle du chat général) et, dans l’app, l’architecture et le branchement sur le routeur.

## 8. Règles de travail

1. Branche `feature/<pole>-<sujet>` depuis `main`. Une PR = une intention.
2. Tests verts avant review.
3. PR crypto : relue par l’autre membre du pôle Protocole et sécurité. Un changement du contrat `CryptoEngine` est aussi relu par Isaac. La clé privée admin n’est jamais dans le dépôt.
4. PR radio ou routage : test décrit sur au moins deux téléphones, trois pour le multi-sauts.
5. PR serveur : pas de journal ni de stockage du clair des messages privés.
6. L’app ne parle pas à la radio, au réseau ni au chiffrement hors des contrats du §6.
7. Un lot est fini quand son critère a été rejoué sur de vrais téléphones par quelqu’un qui ne l’a pas écrit.

## 9. Lots et jalons

Deux pistes avancent **en parallèle** dès le départ : le mesh Bluetooth et le chemin Internet. Elles se rejoignent dans le routeur (L4).

Le serveur n’attend pas la radio. Dès L2, l’app se teste aussi sur émulateur, par Internet, pendant que la radio mûrit sur de vrais téléphones.

| Lot | Piste | Contenu | Critère d’acceptation |
|-----|-------|---------|-----------------------|
| L0 | Tous | Contrats gelés, format binaire et vecteurs de test, crypto réelle, essai radio, simulateur, maquettes, squelette du serveur déployé, CI | Tests verts ; deux Android s’échangent des octets en Bluetooth |
| L1 | Mesh | Chat général et privé en Bluetooth direct, identité, `ack` | Deux téléphones, Wi-Fi et données coupés |
| L2 | Internet | Annuaire, relais chiffré, temps réel, `RelayTransport` | Message privé chiffré livré par Internet, Bluetooth coupé |
| L4 | Jonction | Bascule Bluetooth direct → multi-sauts → Internet ; chat général unifié ; passerelle ; notifications | Une seule copie affichée, quel que soit le chemin |
| | | **Jalon 1 — chat général et privé, en Bluetooth direct et par Internet, sur Android. Premier APK partagé entre membres : 8 janvier 2027 au plus tard.** | |
| L3 | Mesh | Multi-sauts : relais, `ttl`, anti-doublons, limite de débit | Trois téléphones en chaîne, A et C hors de portée directe |
| L5 | App | Lieux IAI : plan embarqué, message « lieu », jeu de lieux signé | Un lieu envoyé et affiché hors ligne |
| L7 | Modération | Signalement, bannissement signé, journal, backoffice, éditeur de lieux | Ban publié puis propagé par le mesh ; un lieu déplacé apparaît dans les apps |
| L6 | Médias | Images et fichiers : Bluetooth direct et Internet, vignettes en multi-sauts | Image livrée en direct ; gros fichier par Internet ; reprise après coupure |
| L8 | iOS | Radio iOS, même format, mêmes contrats | Android et iOS échangent un message, Wi-Fi coupé |
| | | **Jalon 2 — produit complet sur mobile.** | |
| L9 | Web | PWA du même code Flutter, Internet seul | Un utilisateur web et un téléphone s’échangent un message privé chiffré |

Ordre : L1 et L2 en parallèle, dès la fin de L0. L4 seulement si L1 et L2 sont validés. L3, L5 et L7 après le 8 janvier : le retard de décembre ne laisse pas le temps de les tenir dans cet APK. L6 et L8 après le jalon 1.

Le calendrier daté, le contenu minimal de l’APK du 8 janvier et l’ordre de coupe en cas de retard sont dans [SUIVI.md](SUIVI.md). Il suppose que chacun est disponible à plein temps.

**L’app n’est pas ouverte au public avant L7.** Un chat ouvert à tous sans bannissement n’est pas modérable. Jusque-là, elle circule entre membres du club et en démo.

## 10. Décisions à prendre

| # | Décision | Qui | Pour quand |
|---|----------|-----|-----------|
| 1 | Mettre un nom sur chaque route de l’API ; dire qui tient la QA | Chef de projet | Maintenant |
| 2 | Fixer la date du premier comité technique | Chef de projet | Maintenant |
| 3 | Matériel : téléphones Android de marques différentes, un Mac et un iPhone | Chef de projet | Avant L0 |
| 4 | Pile Bluetooth : une page du pôle Radio et mesh (structure du service, qui annonce, qui scanne, contraintes iOS) | Lead Radio et mesh | Fin de L0 |
| 5 | Pile et hébergement du serveur : qui paie, où il tourne | Lead serveur, chef de projet | Fin de L0 |
| 6 | Distribution de l’app pendant les essais : fichier APK partagé entre membres | Décidé | 2 déc. 2026 |
| 7 | Clé admin : qui la détient, comment on la renouvelle | Pôle Protocole et sécurité | Avant L5 |
| 8 | Charte du chat général : interdits, sanctions, durée de conservation côté serveur | Lead App, chef de projet | Avant L7 |
| 9 | Identité sur la PWA : seconde identité ou transfert de clé par QR | Comité technique | Avant L9 |

## 11. Risques

| Risque | Parade |
|--------|--------|
| Le Bluetooth natif est le point le plus dur | Essai radio dès L0, avant toute abstraction. Un pôle dédié |
| iOS limite le Bluetooth en arrière-plan | Essai iOS dès L0 si le matériel existe : ses contraintes dessinent le service Bluetooth. Portage complet en L8 |
| Le pôle serveur attend la radio sans rien faire | Piste Internet en parallèle dès L0 |
| Le périmètre est vaste pour une équipe d’étudiants | Jalons : le texte et la modération d’abord, les médias et iOS ensuite, le web à la fin |
| Spam dans un chat ouvert à tous | Limite de débit dès L3 ; pas d’ouverture au public avant L7 |
| Banni sans Internet qui continue à écrire | Propagation de la liste signée par le mesh, délai documenté |
| Un fichier bloque le mesh | Pas de fichier complet en multi-sauts, priorité aux messages courts |
| Le format diverge entre Dart et Python | Vecteurs de test communs, lus par les deux suites de tests |
| Le serveur voit trop de choses | Messages privés chiffrés, métadonnées minimales, expiration |
| Clé admin perdue ou volée | Signature sur le poste de l’admin, procédure de renouvellement écrite avant L5 |
| Un lead devient un goulot | Un lead par pôle, décisions de contrat au comité technique |
| Isaac dirige le serveur, code dans le mesh et dans l’app, et tient le rôle de chef de projet | L’équipe de l’API ne code que les routes qu’il assigne ; il fournit le squelette et la vérification de signature ; la modération et le backoffice sont après le 8 janvier |
| L’app repose sur deux personnes, dont une à temps partagé | Chat général et privé avant tout le reste ; interface entre les écrans et le routeur écrite en L0 ; les écrans du backoffice vont à l’équipe de l’API |
| Personne ne tient la QA | Chaque lot est rejoué par un membre d’un autre pôle ; décision 1 |
| Le calendrier suppose que chacun est disponible à plein temps | Points de contrôle datés ; ordre de coupe décidé d’avance ; contenu minimal de l’APK fixé |
| Batterie qui se vide | Budget de scan mesuré et réglé dès L3 |
| Pas de serveur faute d’hébergement | Décision 5, prise en L0 |
