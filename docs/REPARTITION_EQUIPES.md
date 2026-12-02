# Répartition des équipes — IAI-CHAT

Complète le [cahier des charges](CAHIER_DES_CHARGES.md) (§7 et §9). Les lots L0 à L9 sont ceux du cahier.

Les personnes nommées sont affectées comme l'équipe l'a décidé. Celles qui n'ont pas encore de nom s'appellent Adjoint 1, Adjoint 2 et Personne 1 à 7. Elles sont réparties sous Boris et sous Isaac.

## Principes

1. **Un pôle = un métier, un lead, des dossiers.** Personne ne dirige deux pôles. Isaac est le seul à travailler dans deux pôles.
2. **Deux pistes en parallèle** dès le départ : le mesh Bluetooth et le chemin Internet. Le pôle serveur n'attend pas la radio.
3. **Un lot est fini quand la QA l'a rejoué** sur de vrais téléphones.

## Vue d'ensemble

| Pôle | Lead | Membres | Possède |
|------|------|---------|---------|
| **Protocole et sécurité** | Ali | Josué | `core_protocol`, `crypto_engine` |
| **Radio et mesh** | Freeze | Benito, Isaac | `mesh_transport`, `ble_radio` |
| **App** | Boris | Adjoint 1, Adjoint 2, Personnes 1, 3, 5 et 7 | `apps/iai_chat`, maquettes |
| **Serveur et admin** | Isaac | Personne 4 | `services/api`, `relay_client`, `apps/backoffice` |
| **Qualité et terrain** | Isaac, comme chef de projet | Personnes 2 et 6 | Parc de téléphones, scénarios, builds |

Isaac travaille dans deux pôles : il tient le serveur et, dans le mesh, il prend le **chemin Internet** (client du serveur, passerelle). Il possède ainsi les deux bouts du même chemin.

### Les personnes sans nom

| Nom provisoire | Sous | Poste | Dès |
|----------------|------|-------|-----|
| Adjoint 1 | Boris | Architecture de l'app | L0 |
| Adjoint 2 | Boris | Fonctionnalités de l'app | L0 |
| Personne 1 | Boris | Mobile conversations | L1 |
| Personne 2 | Isaac | QA | L1 |
| Personne 3 | Boris | Mobile médias et lieux | L1 |
| Personne 4 | Isaac | Backend Python : canal public, notifications, fichiers | L3 |
| Personne 5 | Boris | Mobile intégration : permissions, notifications, build ; puis écrans du backoffice | L1 |
| Personne 6 | Isaac | Second testeur terrain | L3 |
| Personne 7 | Boris | Mobile de renfort ; radio iOS avec Benito si elle a un Mac et un iPhone | L1 |

Les numéros suivent la priorité : si l'équipe compte moins de sept personnes, on retire en partant de la fin. Il n'y a pas de poste de designer : Boris fait le design.

## Pilotage

**Chef de projet : Isaac**qui prépare le suivi. Le rôle couvre ce qui n'appartient à aucun pôle :

| Tâche | L'agent prépare | Isaac fait |
|-------|-----------------|------------|
| Priorités | Propose l'ordre des lots et ce qu'on coupe quand un lot prend du retard | Décide et l'annonce |
| Calendrier | Tient l'état des lots et les dates des jalons, à partir du dépôt | Confirme les dates avec les leads |
| Arbitrage | Rédige l'ordre du jour du comité technique et le journal des décisions | Anime le comité, tranche quand deux leads ne sont pas d'accord |
| Décisions | Suit celles du §10 du cahier : un nom et une date pour chacune | Les fait prendre |
| Personnes | | Pourvoit les postes ouverts, remplace quelqu'un qui s'absente |
| Matériel | | Obtient les téléphones, le Mac, l'hébergement du serveur |
| Extérieur | | Parle au nom du projet devant le club et l'établissement |

L'agent ne travaille que lorsqu'Isaac ouvre une session, et ne connaît du projet que ce qui est écrit dans le dépôt. Ce qui se décide à l'oral doit donc y être noté. L'état des lots, les actions en cours et le journal des décisions sont dans [SUIVI.md](SUIVI.md).

Le chef de projet ne tranche pas les choix techniques à l'intérieur d'un pôle : c'est le rôle du lead.

**Comité technique.** Les quatre leads, la QA et le chef de projet, 30 minutes par semaine. Il possède les contrats entre pôles et le journal des décisions (une ligne par décision : quoi, pourquoi, qui). Tout changement d'une interface gelée s'y décide.

## Qui fait quoi, lot par lot

| Lot | Protocole et sécurité | Radio et mesh | App | Serveur et admin |
|-----|-----------------------|---------------|-----|------------------|
| L0 Fondations | Format binaire, vecteurs de test, crypto réelle, modèle de menaces | Essai radio, simulateur, page « pile Bluetooth » | Maquettes, architecture de l'app, écrans sur données factices | Pile choisie, contrat d'API, squelette déployé |
| L1 Bluetooth direct | Clés des contacts, empreinte, export des clés | `BluetoothTransport`, `MessageRouter` | Chat général et privé branchés, permissions | (avance sur L2) |
| L2 Relais Internet | Vecteurs croisés Dart et Python | `RelayTransport` (Isaac), relu par Freeze | Mode Internet, testable sur émulateur | Annuaire, relais chiffré, temps réel |
| L3 Multi-sauts | | Relais, `ttl`, anti-doublons, limite de débit | États de livraison | Canal public côté serveur |
| L4 Jonction | | Bascule de chemin, passerelle | Chemin affiché, notifications | Notifications push, fusion du canal public |
| L5 Lieux | Type `location`, directive signée | | Plan, sélecteur de lieu | Distribution des directives |
| L6 Médias | Formats et moteur de fichiers, chiffrement | Priorité aux messages courts | Envoi, progression | Stockage temporaire chiffré |
| L7 Modération | Procédure de clé admin, signature locale | Refus des bannis au relais | Signalement, application des directives | Signalements, journal, backoffice |
| L8 iOS | | Radio iOS | Adaptation iOS | Notifications iOS |
| L9 Web | Compilation web vérifiée | | Build web | Annuaire « web seul » |

L7 n'attend pas L6 : la modération entre dans l'APK du 8 janvier. Elle se fait du 23 décembre au 3 janvier, en parallèle de L3 et L4, une fois L2 et les directives signées livrés.

## Constats sur le code actuel (à traiter en L0)

1. **`Packet` est en JSON + base64.** Trop lourd pour le Bluetooth, où une trame fait quelques dizaines à quelques centaines d'octets. Il faut un format binaire compact.
2. **Il n'y a pas de `messageId`.** Impossible de dédoublonner un message reçu par deux chemins.
3. **On ne sait pas ce qui est signé.** Le `ttl` change à chaque saut : il doit être **exclu** des octets signés, sinon la signature casse au premier relais.
4. **`IdentityKeyPair` n'a qu'une clé publique.** Ed25519 (signer) et X25519 (chiffrer) sont deux clés. Le contrat doit le refléter avant le gel.
5. **Un relais ne connaît que le `PeerId` (8 octets).** Il lui faut la clé publique pour vérifier une signature. Elle doit voyager dans `hello` et être mise en cache.
6. **`LanTransport` ne simule qu'un réseau où tout le monde se voit.** Aucun test possible de chaîne A–B–C ni de perte de paquets.

---

# Pôle Protocole et sécurité

Deux personnes, du Dart pur, testable sans téléphone. Chacun relit les PR de l'autre. Un changement du contrat `CryptoEngine` est aussi relu par Isaac, qui vérifie les mêmes signatures côté serveur.

## Ali — Lead, format de paquet et fichiers

**Mission.** Tu possèdes le format qui circule sur la radio et sur Internet. Tous les pôles dépendent de toi en L0, donc ton premier livrable doit sortir vite.

| Quand | Livrable |
|-------|----------|
| L0 | `Packet` v1 binaire, avec `messageId`, `flags` et tous les types |
| L0 | Définition des **octets signés** (tout sauf `ttl`) et des octets chiffrés |
| L0 | Fragmentation et réassemblage : un paquet plus grand qu'une trame est coupé, remis dans l'ordre, fragments manquants détectés |
| L0 | `docs/PROTOCOLE.md` : le format, octet par octet |
| L0 | CI des packages : `dart analyze`, `dart test`, et compilation web |
| L1 | Mémorisation des clés des contacts à la première rencontre, avec alerte si une clé change |
| L1 | Empreinte courte lisible et contenu du QR pour la vérification face à face |
| L2 | Vecteurs croisés avec Isaac : signé en Dart et vérifié en Python, et l'inverse |
| L5 | Type `location` et format des directives `admin` (version, expiration) |
| L6 | Formats `file_meta` / `file_chunk` et moteur de transfert : reprise, intégrité |

**Comment t'y prendre**

1. **Commence par les vecteurs de test**, avant le code : un paquet exemple en hexadécimal, avec le résultat attendu. Mets-les dans un **fichier JSON neutre**, lu par les tests Dart et par ceux du serveur Python. Ce fichier sert de vérité à tous, y compris iOS plus tard.
2. **Budget d'octets.** Compte l'en-tête : version, type, flags, `ttl`, deux `PeerId`, `messageId`. La signature Ed25519 fait déjà 64 octets, donc chaque champ superflu pèse sur les petits messages.
3. **Garde le JSON comme vue de debug**, pas comme format de fil.
4. **Versionne dès le départ.** Un paquet de version inconnue est ignoré proprement, sans exception qui fait planter le relais.
5. **Un décodeur ne doit jamais planter** sur des octets quelconques. Tout téléphone du mesh peut envoyer n'importe quoi : teste avec des données tronquées et aléatoires.
6. **Pour la fragmentation**, mets l'identifiant du message, l'index et le total dans chaque fragment. Prévois une expiration des paquets incomplets, sinon la mémoire d'un relais grossit sans fin.
7. **Relis les PR crypto de Josué comme un attaquant.** Que se passe-t-il si cet octet change ? si ce champ manque ? si on rejoue ce paquet ?

**Tu as fini L0 quand** : les vecteurs passent en Dart, les autres pôles codent contre ton format sans te demander de le changer, et le décodeur résiste aux données aléatoires.

## Josué — Chiffrement, signatures et clé admin

**Mission.** Remplacer `UnimplementedCryptoEngine` par une vraie implémentation, puis tout ce qui touche à la clé d'administration.

| Quand | Livrable |
|-------|----------|
| L0 | Contrat `CryptoEngine` corrigé : identité à **deux clés** (signature + échange de clés) |
| L0 | `generateIdentity`, `sign`, `verify`, puis `encrypt` / `decrypt` |
| L0 | `PeerId` dérivé de la clé publique, avec Ali |
| L0 | **Modèle de menaces**, une page : pour chaque acteur (relais, serveur, banni, faux admin), ce qu'il voit et ce qu'il peut faire |
| L1 | Export et import des clés, pour que l'app les range dans le stockage sécurisé du téléphone |
| L5 | Vérification des directives admin : clé publique embarquée, signature, **version croissante**, **expiration**. À livrer pour le 22 décembre : la modération en dépend |
| L5 | Outil en ligne de commande `tools/admin_sign` pour signer une directive. Même date |
| L6 | Chiffrement des fichiers, par fragments |
| L7 | **Procédure de clé admin** : qui la détient, comment on la renouvelle. Signature locale dans le backoffice |

**Comment t'y prendre**

1. **Utilise une bibliothèque auditée.** `cryptography` est déjà prévue (ligne commentée dans `pubspec.yaml`). Aucun algorithme maison, aucune combinaison improvisée de primitives.
2. **Schéma de chiffrement** : une clé éphémère X25519 par message, une dérivation de clé, puis un chiffrement authentifié. Vérifie les noms exacts dans la doc de la lib, ne les devine pas.
3. **Nonces.** Jamais deux fois le même avec la même clé. Avec une clé éphémère par message, ce risque disparaît.
4. **Teste le négatif autant que le positif** : message modifié d'un octet, mauvaise clé, signature d'un autre, paquet tronqué. Tous doivent échouer proprement.
5. **Ne journalise jamais** de clé privée ni de clair.
6. **Livre `sign` et `verify` en premier.** Le routeur et le serveur en ont besoin avant `encrypt`. Le modèle de menaces vient juste après.
7. **Anti-rejeu des directives.** Une signature valide ne suffit pas : on pourrait rejouer une vieille liste de bannissement. Chaque directive porte une version, et l'app n'accepte que plus récent.
8. **La clé privée admin reste sur le poste de l'admin.** Le backoffice prépare la directive, l'admin signe localement, le serveur ne reçoit que le résultat.
9. **L'outil en ligne de commande d'abord.** Il permet de tester toute la chaîne des directives avant que le backoffice existe.

**Tu as fini L0 quand** : aller-retour chiffré et déchiffré, signatures vérifiées, tous les cas négatifs échouent, contrat gelé.

**Tu as fini L5 quand** : une directive signée est acceptée ; une directive modifiée, expirée ou plus ancienne est refusée.

---

# Pôle Radio et mesh

Le risque technique numéro un. Trois métiers : la radio se fait sur de vrais téléphones, le routage sur un simulateur, le chemin Internet contre le serveur.

## Freeze — Lead, routage et relais

**Mission.** Décider par où part un message et le faire arriver. Tu possèdes `MessageRouter`, la logique de relais et l'interface `MeshTransport`. Le routeur est le point de rencontre avec l'app et le serveur : c'est pour ça que tu es lead.

| Quand | Livrable |
|-------|----------|
| L0 | **Simulateur de réseau** : étendre `LanHub` pour définir qui voit qui (chaîne, île isolée), avec perte de paquets et latence |
| L1 | `MessageRouter` : envoi, accusés de réception, état de chaque message |
| L2 | Revue de `RelayTransport`, écrit par Isaac contre ton interface |
| L3 | Relais : `ttl`, cache anti-doublons, délai aléatoire, limite de débit par expéditeur |
| L3 | Vérification avant relais : signature valide, expéditeur non banni |
| L4 | Bascule Bluetooth direct → multi-sauts → Internet, dédoublonnage entre chemins |

**Comment t'y prendre**

1. **Construis le simulateur d'abord.** Tu testes A–B–C, une coupure du réseau, 30 % de perte, sans un seul téléphone. Chaque règle de routage s'écrit comme un test.
2. **Inondation contrôlée.** Un relais retransmet un paquet nouveau, une seule fois, en décrémentant `ttl`. Sans cache, les paquets tournent en boucle ; sans `ttl`, ils ne s'arrêtent jamais.
3. **Évite la tempête de diffusion.** Dix téléphones qui reçoivent le même paquet ne doivent pas le retransmettre au même instant. Un délai aléatoire, et l'abandon du relais si un voisin l'a déjà fait.
4. **Une machine à états par message** : en attente → livré en direct, par relais, par Internet, ou échec. Elle pilote ce que l'app affiche. Le délai de bascule vers Internet est un paramètre.
5. **Pas de code radio dans le routeur.** Tu parles à `MeshTransport`. `mesh_transport` reste en Dart pur.

**Tu as fini quand** : sur le simulateur, A atteint C par B avec 30 % de perte sans doublon ; puis la même chose sur trois téléphones ; puis, sans Bluetooth, le message arrive par Internet une seule fois.

## Benito — Radio Bluetooth Android

**Mission.** Faire passer des octets d'un téléphone à l'autre en Bluetooth, de façon fiable. Attaque ce risque en premier.

| Quand | Livrable |
|-------|----------|
| L0 | **Essai minimal** : deux Android s'échangent des octets bruts. Pas d'abstraction, pas de crypto |
| L0 | **Page « pile Bluetooth »** : structure du service, qui annonce, qui scanne, contraintes iOS connues |
| L1 | Plugin `packages/ble_radio` (Kotlin) et `BluetoothTransport` : démarrage, arrêt, pairs à portée, envoi, réception |
| L1 | Mesures : débit, portée, temps de connexion, consommation |
| L3 | Plusieurs connexions simultanées, reconnexions |
| L8 | Portage iOS, avec la personne Radio iOS si elle existe |

**Comment t'y prendre**

1. **Fais l'essai avant de concevoir.** Deux vrais téléphones, des octets qui passent. Tout le reste dépend de ce que tu y apprends.
2. **Écris la radio en natif.** Chaque téléphone doit scanner et annoncer en même temps ; les plugins Flutter couvrent mal l'annonce. Ton plugin n'échange que des trames brutes avec Dart.
3. **Un service Bluetooth simple** : un identifiant de service propre à IAI-CHAT, une caractéristique pour écrire, une pour notifier.
4. **Respecte la taille de trame négociée.** La fragmentation est le travail d'Ali : n'invente pas un second format.
5. **Permissions Android.** Scan, annonce et connexion se demandent à l'exécution. Pour relayer écran éteint, il faut un service au premier plan avec une notification visible : vois-le tôt avec le pôle App.
6. **Mesure le nombre de connexions** que tes téléphones supportent, au lieu de le supposer.
7. **Lis comment Bitchat a structuré son service Bluetooth.** Vérifie sa licence avant de reprendre du code.
8. **Teste sur des marques différentes.** Les piles Bluetooth varient beaucoup.

**Tu as fini L1 quand** : deux téléphones se découvrent, échangent 1000 trames sans perte et se retrouvent après une coupure, Wi-Fi et données éteints.

## Isaac — Chemin Internet

**Mission.** Tu tiens les deux bouts du chemin Internet : le serveur (pôle Serveur et admin) et son client dans l'app.

| Quand | Livrable |
|-------|----------|
| L0 | Contrat entre le routeur et le serveur, en une page, validé avec Freeze |
| L2 | `packages/relay_client` : `RelayTransport`, le client Dart du serveur, relu par Freeze |
| L4 | Passerelle du chat général : remonter au serveur les messages publics entendus sur le mesh, fusionner les deux flux |

**Limite.** Tu ne prends ni la radio ni le relais multi-sauts : le serveur occupe déjà l'essentiel de ton temps.

## Radio iOS — Personne 7, sous condition

**Condition.** Un Mac et un iPhone. Si la Personne 7 ne les a pas, celui de l'équipe qui les a prend ce poste. Si personne ne les a, le poste n'existe pas et iOS attend L8.

| Quand | Livrable |
|-------|----------|
| L0 | Essai : un iPhone et un Android s'échangent des octets avec le même service Bluetooth |
| L0 | Liste des contraintes iOS (arrière-plan, annonce) versée dans la page de Benito |
| L1 à L7 | Essais radio à plusieurs téléphones avec Benito et la QA |
| L8 | Partie Swift de `ble_radio` |

Pourquoi si tôt : iOS restreint l'annonce et le scan quand l'app est en arrière-plan. Ces contraintes dessinent le service Bluetooth. Les découvrir en L8 obligerait à le refaire.

---

# Pôle App

Tout ce que l'utilisateur voit. Le pôle travaille dès L0 sur des données factices, puis sur émulateur par Internet (L2), puis sur téléphone en Bluetooth.

## Boris — Lead, produit et design

| Responsabilité | Détail |
|----------------|--------|
| Produit | Ordre des écrans, ce qui entre dans chaque démo, arbitrages d'usage |
| Design | Fait les maquettes : chat général, privé, pairs à portée, état d'un message, fichier, plan des lieux, backoffice |
| Système de design | Couleurs, composants, parcours des permissions, états vides et d'erreur |
| Lieux | Plan de l'établissement et liste de départ des lieux, avec des identifiants stables (L5) |
| Charte | Règles du chat général, sanctions, durée de conservation (avant L7) |
| Démo | Script de 5 minutes, répétitions avec la QA |

**Pièges à éviter**

- Dessiner des maquettes qui supposent Internet partout : l'app doit expliquer ses états hors ligne.
- Trancher les choix techniques de l'app : c'est le rôle de l'Adjoint 1.
- Livrer les maquettes tard : les développeurs mobile en dépendent dès L0. Les écrans du chat général et privé passent en premier.

## Adjoint 1 — Architecture

| Responsabilité | Détail |
|----------------|--------|
| Architecture | Gestion d'état, navigation, découpage en modules |
| Transports | Injection selon la plateforme : Bluetooth et Internet sur mobile, Internet seul sur le web |
| Stockage | Historique sur l'appareil ; clés dans le stockage sécurisé du système |
| Radio côté app | Demande des permissions, service au premier plan, avec Benito |
| Revue | Relit les PR de l'app ; fournit un build installable à la QA |

**Piège à éviter** : appeler la radio ou chiffrer depuis un écran. Tout passe par `MessageRouter` et `CryptoEngine`.

## Adjoint 2 — Fonctionnalités

| Responsabilité | Détail |
|----------------|--------|
| Écrans | Découpe les maquettes en tâches, les répartit entre les Personnes 1, 3, 5 et 7, vérifie le résultat contre la maquette |
| Suivi | Tient l'état des lots côté app, lot par lot (tableau ci-dessous) |
| Code | Écrit les écrans avec elles, en commençant par les conversations |
| Backoffice | Détache la Personne 5 auprès d'Isaac pour les écrans du backoffice (L7) |

## Personne 1 — Mobile conversations

Écrans du chat général et privé, liste des pairs, états de livraison.

## Personne 3 — Mobile médias et lieux

Plan hors ligne et sélecteur de lieu (L5). Images et fichiers : compression, vignette, suppression des métadonnées, progression (L6). Build web (L9).

## Personne 5 — Mobile intégration

Demande des permissions Bluetooth, service au premier plan, notifications, avec l'Adjoint 1. Build installable pour la QA à chaque étape. En L7, à partir du 23 décembre, écrans du backoffice auprès d'Isaac.

## Personne 7 — Mobile de renfort

Renforce les conversations jusqu'à l'APK du 8 janvier. Prend la radio iOS avec Benito si elle a un Mac et un iPhone.

## Le pôle App, lot par lot

| Lot | Il livre | Il attend |
|-----|----------|-----------|
| L0 | Maquettes, architecture, écrans sur données factices | Contrats gelés |
| L1 | Chat général et privé en Bluetooth, permissions | `BluetoothTransport`, `MessageRouter` |
| L2 | Mode Internet, utilisable sur émulateur | `RelayTransport`, serveur |
| L3 | États de livraison | État de message du routeur |
| L4 | Chemin affiché, notifications | Bascule de chemin, notifications push |
| L5 | Plan, sélecteur de lieu, message « lieu » | Type `location`, directive signée |
| L6 | Images et fichiers | Moteur de fichiers, stockage serveur |
| L7 | Signalement, application des bannissements et des lieux | Vérification des directives |
| L8 | Adaptation iOS | Radio iOS |
| L9 | Build web | Annuaire « web seul » |

---

# Pôle Serveur et admin

Le pôle démarre en L0, en parallèle de la radio. Son premier résultat (L2) sert tout le monde : l'app se teste par Internet sur émulateur.

## Isaac — Serveur et backoffice

**Mission.** Tu tiens le serveur Python, puis la modération et le backoffice, avec la Personne 4 à partir de L3. La modération entre dans l'APK du 8 janvier. Ajouté à ta part du mesh et au rôle de chef de projet, c'est le poste le plus chargé du projet : l'ordre ci-dessous compte.

| Quand | Livrable |
|-------|----------|
| L0 | Pile confirmée en une page. Recommandation : FastAPI, PostgreSQL, WebSocket, FCM, PyNaCl |
| L0 | Contrat d'API écrit, gelé avec les autres interfaces. Squelette déployé, hébergement décidé |
| L2 | **Annuaire** : une identité (clé publique) → son jeton de notification. L'inscription prouve qu'on possède la clé |
| L2 | **Relais privé** : stocke et rend des octets chiffrés, avec expiration. Ne lit que le destinataire |
| L2 | Temps réel, pour que le téléphone reçoive sans attendre |
| L3 | **Canal public** : vérifie la signature, limite le débit, garde un historique court, diffuse |
| L4 | Notifications : réveiller le téléphone quand un message attend |
| L5 | Distribution des directives déjà signées. Le serveur ne les signe pas |
| L6 | Stockage temporaire de fichiers chiffrés, taille maximale, expiration |
| L7 | Signalements, sanctions, journal non modifiable, comptes et rôles des admins |
| L7 | `apps/backoffice` en Flutter web : signalements, fiche d'une identité, sanctions, éditeur de lieux sur le plan, signature locale des directives |

**Pour que ça tienne**

1. **L2 d'abord, et rien d'autre** : l'annuaire et le relais privé. C'est ce qui débloque le pôle App sur émulateur.
2. **Dans le mesh, reste sur le chemin Internet.** La radio est à Benito, le routage à Freeze.
3. **Une page de déploiement** : comment redémarrer, restaurer, mettre à jour. La Personne 4 doit pouvoir relancer le serveur sans toi.
4. **Du 23 décembre au 3 janvier, tu as deux chantiers : la passerelle et la modération.** La bascule est à Freeze, le canal public et les notifications à la Personne 4. Si l'un des deux retarde l'autre, la passerelle passe d'abord.
5. **Modération : le bannissement d'abord, les écrans ensuite.** Une liste signée avec `tools/admin_sign`, refusée par le serveur et par l'app, prouve toute la chaîne sans backoffice. C'est ton point de contrôle du 29 décembre.
6. **Le backoffice est le plus gros morceau.** Ses écrans sont du Flutter : la Personne 5 les écrit pendant que tu fais les routes et la signature. S'il n'est pas validé le 3 janvier, on bannit avec l'outil en ligne de commande.
7. **Fais relire les parties sensibles** par Ali ou Josué : vérification de signature, contenu des journaux.

## Personne 4 — Backend

Elle prend ce qui ne bloque pas L2, pour que tu restes sur l'annuaire et le relais privé.

| Quand | Livrable |
|-------|----------|
| L0 à L2 | Prend en main le serveur : l'installe, le lance, écrit ses tests |
| L3 | Canal public : vérification de signature, limite de débit, historique court |
| L4 | Notifications |
| L6 | Stockage temporaire de fichiers chiffrés |
| L7 | Signalements, sanctions, journal |

## Règles du serveur

1. **Il ne lit que l'en-tête d'un paquet.** Jamais la charge utile d'un message privé.
2. **Les vecteurs de test d'Ali tournent dans les tests Python.** Un changement de format les casse tout de suite, ce qui est voulu.
3. **Aucun clair dans les journaux**, y compris les journaux d'erreur.
4. **Tout expire** : messages en attente, fichiers, historique public.
5. **Limite de débit dès la première version**, à l'inscription et par identité.

---

# Qualité et terrain

## Personne 2 — QA, et Personne 6 — second testeur

La Personne 2 tient le poste. La Personne 6 la rejoint pour les essais à trois téléphones et plus (L3).

| Responsabilité | Détail |
|----------------|--------|
| Parc | Téléphones de marques et de versions différentes, prêtés ou empruntés |
| Scénarios | Un scénario écrit par lot, tiré de son critère d'acceptation |
| Verdict | Un lot n'est pas fini sans son accord |
| Bugs | Rapports reproductibles, tri avec les leads |
| Répétitions | Démo rejouée avant chaque présentation, Wi-Fi et données coupés |

La QA siège au comité technique et rend compte au chef de projet, pas à un pôle.

---

# Fonctionnement

| Règle | Détail |
|-------|--------|
| Point de pôle | 15 minutes, deux à trois fois par semaine : fait, à faire, bloqué |
| Comité technique | 30 minutes par semaine : contrats, blocages entre pôles, état des lots |
| Contrat écrit | Toute interface entre deux pôles tient en une page, validée par les deux avant de coder |
| Revue | Protocole et crypto : Ali et Josué se relisent. Radio et routage : Freeze et Benito se relisent ; Freeze relit `RelayTransport`. App : l'Adjoint 1. Serveur : Isaac et la Personne 4 se relisent ; Ali ou Josué pour les parties sensibles |
| Démo interne | Toutes les deux semaines, sur de vrais téléphones |
| Ordre en L0 | Ali sort le format → Josué sort `sign` et `verify` → le reste démarre. Benito et Isaac n'attendent personne |
