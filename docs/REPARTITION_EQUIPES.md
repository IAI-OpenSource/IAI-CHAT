# Répartition des équipes — IAI-CHAT

Complète le [cahier des charges](CAHIER_DES_CHARGES.md) (§7 et §9). Les lots L0 à L9 sont ceux du cahier.

L'équipe compte onze personnes, toutes nommées. Cette répartition date du 13 décembre 2026. Elle remplace celle du 2 décembre, qui prévoyait deux adjoints et sept personnes sans nom.

## Principes

1. **Un pôle = un métier, un lead, des dossiers.** Isaac est le seul à travailler dans plusieurs pôles : il dirige le serveur, tient le chemin Internet dans le mesh et code l'app avec Boris.
2. **Deux pistes en parallèle** dès le départ : le mesh Bluetooth et le chemin Internet. Le pôle serveur n'attend pas la radio.
3. **Un lot est fini quand il a été rejoué sur de vrais téléphones** par quelqu'un qui ne l'a pas écrit.

## Vue d'ensemble

| Pôle | Lead | Membres | Possède |
|------|------|---------|---------|
| **Protocole et sécurité** | Ali | Josué | `core_protocol`, `crypto_engine` |
| **Radio et mesh** | Freeze | Benito, Isaac | `mesh_transport`, `ble_radio` |
| **App** | Boris | Isaac | `apps/iai_chat`, maquettes |
| **Serveur et admin** | Isaac | Olivier, Mawaki, Phanuel, Beni, Renel | `services/api`, `relay_client`, `apps/backoffice` |

Isaac travaille dans trois pôles, en plus du rôle de chef de projet :

- **Serveur et admin** : il dirige l'équipe de l'API.
- **Radio et mesh** : il prend le **chemin Internet** (client du serveur, passerelle). Il possède ainsi les deux bouts du même chemin.
- **App** : il prend l'architecture et le branchement sur le routeur, pendant que Boris fait le design et les écrans.

### Postes sans titulaire

| Poste | En attendant |
|-------|--------------|
| QA | Chaque lot est rejoué par un membre d'un autre pôle, désigné par le chef de projet |
| Radio iOS | Le poste n'existe que si un membre de l'équipe a un Mac et un iPhone. Sinon iOS attend L8 |

Il n'y a pas de poste de designer : Boris fait le design.

## Pilotage

**Chef de projet : Isaac.** Il prépare le suivi. Le rôle couvre ce qui n'appartient à aucun pôle :

| Tâche | Isaac |
|-------|--------|
| Priorités | Décide l'ordre des lots et ce qu'on coupe quand un lot prend du retard, et l'annonce |
| Calendrier | Tient l'état des lots et les dates, à partir du dépôt, et les confirme avec les leads |
| Arbitrage | Anime le comité, rédige le journal des décisions, tranche quand deux leads ne sont pas d'accord |
| Décisions | Fait prendre celles du §10 du cahier : un nom et une date pour chacune |
| Personnes | Pourvoit les postes ouverts, remplace quelqu'un qui s'absente |
| Matériel | Obtient les téléphones, le Mac, l'hébergement du serveur |
| Extérieur | Parle au nom du projet devant le club et l'établissement |

Ce qui se décide à l'oral doit être noté dans le dépôt. L'état des lots, les actions en cours et le journal des décisions sont dans [SUIVI.md](SUIVI.md).

Le chef de projet ne tranche pas les choix techniques à l'intérieur d'un pôle : c'est le rôle du lead.

**Comité technique.** Les quatre leads (Ali, Freeze, Boris, Isaac), 30 minutes par semaine. Isaac y siège comme lead du serveur et comme chef de projet. Le comité possède les contrats entre pôles et le journal des décisions (une ligne par décision : quoi, pourquoi, qui). Tout changement d'une interface gelée s'y décide.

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

**Limite.** Tu ne prends ni la radio ni le relais multi-sauts : le serveur, l'app et le pilotage occupent déjà ton temps.

## Radio iOS — poste ouvert, sous condition

**Condition.** Un Mac et un iPhone. Le membre de l'équipe qui les a prend ce poste en plus du sien. Si personne ne les a, le poste n'existe pas et iOS attend L8.

| Quand | Livrable |
|-------|----------|
| L0 | Essai : un iPhone et un Android s'échangent des octets avec le même service Bluetooth |
| L0 | Liste des contraintes iOS (arrière-plan, annonce) versée dans la page de Benito |
| L1 à L7 | Essais radio à plusieurs téléphones avec Benito |
| L8 | Partie Swift de `ble_radio` |

Pourquoi si tôt : iOS restreint l'annonce et le scan quand l'app est en arrière-plan. Ces contraintes dessinent le service Bluetooth. Les découvrir en L8 obligerait à le refaire.

---

# Pôle App

Tout ce que l'utilisateur voit. Le pôle travaille dès L0 sur des données factices, puis sur émulateur par Internet (L2), puis sur téléphone en Bluetooth.

Deux personnes : Boris fait ce qui se voit, Isaac ce qui est derrière. La frontière entre les deux est une interface écrite en L0, pour que chacun avance sans attendre l'autre.

## Boris — Lead, produit, design et écrans

| Responsabilité | Détail |
|----------------|--------|
| Produit | Ordre des écrans, ce qui entre dans chaque démo, arbitrages d'usage |
| Design | Fait les maquettes : chat général, privé, pairs à portée, état d'un message, fichier, plan des lieux, backoffice |
| Système de design | Couleurs, composants, parcours des permissions, états vides et d'erreur |
| Écrans | Écrit les écrans en Flutter, sur des données factices d'abord : chat général, chat privé, pairs à portée, états de livraison |
| Lieux | Plan de l'établissement et liste de départ des lieux, avec des identifiants stables (L5) |
| Charte | Règles du chat général, sanctions, durée de conservation (avant L7) |
| Démo | Script de 5 minutes, répété sur de vrais téléphones |

**Pièges à éviter**

- Dessiner des maquettes qui supposent Internet partout : l'app doit expliquer ses états hors ligne.
- Passer trop de temps sur les maquettes : tu es aussi celui qui code les écrans. Les maquettes du chat général et privé suffisent pour démarrer.
- Appeler la radio, le réseau ou le chiffrement depuis un écran : un écran ne parle qu'à l'interface fournie par Isaac.

## Isaac — Architecture et branchement

| Responsabilité | Détail |
|----------------|--------|
| Architecture | Gestion d'état, navigation, découpage en modules |
| Interface des écrans | Ce qu'un écran peut demander : envoyer, lister les conversations, écouter les messages et leur état. Une version factice pour Boris, puis la vraie |
| Transports | Injection selon la plateforme : Bluetooth et Internet sur mobile, Internet seul sur le web |
| Stockage | Historique sur l'appareil ; clés dans le stockage sécurisé du système |
| Radio côté app | Demande des permissions, service au premier plan, avec Benito |
| Build | Un APK installable à chaque étape |

**Piège à éviter** : appeler la radio ou chiffrer depuis un écran. Tout passe par `MessageRouter` et `CryptoEngine`.

## Pour tenir à deux

1. **L'interface des écrans d'abord.** Isaac l'écrit avec une version factice. Boris code contre elle pendant qu'Isaac branche le routeur derrière.
2. **Le chat général et le chat privé avant tout le reste.** Les lieux (L5) et le signalement (L7) ne commencent pas tant que L1 et L2 ne sont pas branchés.
3. **Les écrans du backoffice ne sont pas dans l'APK du 8 janvier.** L'équipe de l'API ne fait pas de Flutter : elle ne code que des routes.
4. **Vous vous relisez l'un l'autre.**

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

Six personnes : Isaac, Olivier, Mawaki, Phanuel, Beni et Renel. Le pôle démarre tout de suite, en parallèle de la radio. Son premier résultat sert l'app : un message privé chiffré livré par Internet, sur émulateur.

## Isaac — Lead du serveur

**Mission.** Tu décides des routes et tu dis à chacun laquelle il code. Olivier, Mawaki, Phanuel, Beni et Renel n'ont pas à choisir l'architecture, le déploiement, le backoffice ni la crypto : ils codent la route que tu leur donnes, et c'est tout.

| Quand | Ce que tu fais toi-même |
|-------|-------------------------|
| 14 déc. | Mettre un nom dans le tableau des routes |
| Cette semaine | Squelette du serveur qui tourne, avec une route de santé. Recommandation : FastAPI |
| Cette semaine | Vérification de signature, écrite une fois, appelée par les routes, relue par Ali ou Josué |
| Chaque route | Relire la PR avant de la merger |

**Pour que ça tienne**

1. **Une route = une personne = une PR.** Tu écris sur la ligne ce qu'elle reçoit, ce qu'elle renvoie et les cas de refus. La personne ne décide rien de plus.
2. **Les quatre routes du tableau d'abord.** Ce sont celles de l'APK du 8 janvier. Tu n'en assignes pas d'autres tant qu'elles ne sont pas mergées.
3. **La cinquième personne** a l'expiration des messages en attente. Le tirage du 14 décembre la donne à Olivier.
4. **Dans le mesh, tu restes sur le chemin Internet.** La radio est à Benito, le routage à Freeze.
5. **Le backoffice et la modération ne sont pas dans cet APK.** On y reviendra après le 8 janvier.

## Olivier, Mawaki, Phanuel, Beni, Renel — les routes

Chacun code uniquement la route dont le nom est le sien. Il la fait marcher, y compris les refus indiqués, avec un test. Il n'ajoute pas de route, il ne change pas le format, il ne choisit pas la base de données.

Les noms ont été tirés au sort le 14 décembre. Le corps exact de chaque route est dans [CONTRAT_ROUTEUR_SERVEUR.md](CONTRAT_ROUTEUR_SERVEUR.md). Tout le monde lit et écrit dans `services/api/app/memoire.py`. Personne ne choisit de base de données.

| Route | Elle fait | Elle refuse | Qui |
|-------|-----------|-------------|-----|
| `POST /v1/identites` | Enregistre une clé publique et son jeton de notification. L'inscription prouve qu'on possède la clé | Preuve fausse, clé déjà enregistrée autrement | Renel |
| `POST /v1/boite/{peerId}` | Stocke des octets chiffrés pour un destinataire, avec une date d'expiration | Destinataire inconnu, message trop gros | Phanuel |
| `GET /v1/boite/{peerId}` | Rend les messages en attente et les retire | Demandeur qui n'est pas le destinataire | Beni |
| WebSocket `/v1/flux` | Pousse un message au téléphone quand il est connecté | Identité inconnue | Mawaki |
| Expiration | Retire de la boîte les messages dont la date est passée. Phanuel et Beni appellent cette fonction | | Olivier |

Isaac peut renommer un chemin avant le vendredi 18 décembre. Après le gel, un chemin ne change plus.

Les routes d'après l'APK (canal public, notifications, fichiers, signalements) ne sont pas assignées.

### Pour vous cinq

Branche `feature/serveur-<ton-prenom>` depuis `feature/serveur-squelette`. Une PR, un seul fichier de route, plus le test. Tu remplaces le `501` de ta route. Tu ne changes pas les noms des champs du contrat. Tu ne mets aucun message en clair dans un `print` ni dans un journal.

Lance les tests depuis `services/api` : `.venv/bin/pytest`.

### Renel — `POST /v1/identites`

Fichier : `app/routes/identites.py`.

La route reçoit `cle_publique`, `preuve` et `jeton_notification`. Elle répond `201` quand l'identité est enregistrée dans `memoire.identites` (la clé publique vers le jeton).

1. Si un champ manque, FastAPI répond `422`. Décris le corps avec un modèle Pydantic, ne lis pas le JSON à la main.
2. Si `preuve` est vide, réponds `401`. N'appelle pas `verifier_signature` : elle échoue toujours tant qu'Ali et Josué n'ont pas livré. Laisse une ligne en commentaire à l'endroit où Isaac la branchera vendredi.
3. Si la clé est déjà là avec un autre jeton, réponds `409`. Si c'est le même jeton, réponds `201` sans rien changer.
4. Ajoute un test pour chacun de ces trois cas, et retire l'attente du `501` pour cette route.

### Phanuel — `POST /v1/boite/{peerId}`

Fichier : `app/routes/boite.py`, fonction `deposer`.

La route reçoit `octets` (base64) et `expire_le`. Elle répond `202`. Elle ne décode pas `octets` pour en lire le contenu : elle vérifie seulement que le base64 est valide et que sa taille décodée ne dépasse pas `memoire.TAILLE_MAX_OCTETS`.

1. Base64 invalide : `400`. Trop gros : `413`.
2. `peerId` doit être 16 caractères hexadécimaux, sinon `404`. Le lien avec la clé publique arrivera avec Josué. Tu ne le devines pas.
3. Appelle `memoire.retirer_expires(peer_id, maintenant)` avant d'ajouter le message. C'est la fonction d'Olivier. Tu ne l'écris pas.
4. Ajoute le message dans `memoire.boites`, puis appelle `memoire.pousser(peer_id, octets)`. C'est la fonction de Mawaki.
5. Teste le `202`, le `413` et le `404`.

### Beni — `GET /v1/boite/{peerId}`

Fichier : `app/routes/boite.py`, fonction `retirer`.

La route répond `200` avec `{"messages": [{"octets", "expire_le"}, ...]}`, puis elle vide la liste de ce `peerId`. Un second appel rend une liste vide.

1. Appelle `memoire.retirer_expires` avant de lire. Les messages déjà expirés ne sortent pas dans la réponse.
2. Le `403` (le demandeur n'est pas le destinataire) attend la signature, vendredi. Aujourd'hui tu ne l'inventes pas : laisse un commentaire à l'endroit du refus. Le client actuel n'envoie pas d'en-tête.
3. Teste qu'un message déposé est rendu une fois, puis plus du tout.

### Mawaki — WebSocket `/v1/flux`

Fichier : `app/routes/flux.py`, et le corps de `memoire.pousser`.

Le client envoie d'abord `{"peer_id": "<hex>"}`. Ensuite le serveur lui pousse `{"octets": "<base64>"}` à chaque dépôt de Phanuel.

1. Si `peer_id` manque ou n'est pas 16 caractères hexadécimaux, ferme la socket. C'est le refus « identité inconnue ».
2. Range la socket dans `memoire.connexions[peer_id]`. Retire-la quand le client part.
3. `pousser` envoie le JSON à chaque socket de ce `peer_id`. Une socket déjà fermée est retirée, elle ne fait pas échouer le dépôt.
4. Remplace le test qui attend `route non implementee`.

### Olivier — expiration

Fichier : le corps de `memoire.retirer_expires`. Pas une route.

Phanuel et Beni t'appellent avant d'écrire ou de lire. Tu enlèves de `memoire.boites[peer_id]` tout message dont `expire_le` est passé par rapport à `maintenant`. Tu ne touches pas au reste.

1. Une liste absente ne lève pas d'erreur.
2. Compare les dates en UTC.
3. Teste avec un message expiré et un message encore valable : seul le second reste.

## Règles du serveur

1. **Il ne lit que l'en-tête d'un paquet.** Jamais la charge utile d'un message privé.
2. **Les vecteurs de test d'Ali tournent dans les tests Python.** Un changement de format les casse tout de suite, ce qui est voulu.
3. **Aucun clair dans les journaux**, y compris les journaux d'erreur.
4. **Tout expire** : messages en attente, fichiers, historique public.
5. **Limite de débit dès la première version**, à l'inscription et par identité.

---

# Qualité et terrain

## QA — pas de titulaire

Personne ne tient ce poste depuis le 13 décembre. Le travail reste à faire, donc il est réparti :

| Responsabilité | Qui, en attendant |
|----------------|-------------------|
| Parc : téléphones de marques et de versions différentes, prêtés ou empruntés | Chef de projet, Benito |
| Scénarios : un par lot, tiré de son critère d'acceptation | Le lead du lot |
| Verdict : un lot n'est pas fini sans lui | Un membre d'un autre pôle, désigné par le chef de projet, rejoue le scénario |
| Bugs : rapports reproductibles | Celui qui a rejoué ; tri par le lead du lot |
| Répétitions : démo rejouée avant chaque présentation, Wi-Fi et données coupés | Boris |

Dans ce document et dans le suivi, « QA » désigne ce verdict. Celui qui le rend en répond au chef de projet, pas au pôle qui a écrit le lot.

---

# Fonctionnement

| Règle | Détail |
|-------|--------|
| Point de pôle | 15 minutes, deux à trois fois par semaine : fait, à faire, bloqué |
| Comité technique | 30 minutes par semaine : contrats, blocages entre pôles, état des lots |
| Contrat écrit | Toute interface entre deux pôles tient en une page, validée par les deux avant de coder |
| Revue | Protocole et crypto : Ali et Josué se relisent. Radio et routage : Freeze et Benito se relisent ; Freeze relit `RelayTransport`. App : Boris et Isaac se relisent. Serveur : Isaac relit chaque route ; Ali ou Josué relisent la vérification de signature |
| Démo interne | Toutes les deux semaines, sur de vrais téléphones |
| Ordre en L0 | Ali sort le format → Josué sort `sign` et `verify` → le reste démarre. Benito et Isaac n'attendent personne |
