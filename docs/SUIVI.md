# Suivi — IAI-CHAT

Dernière mise à jour : 2 décembre 2026.

Ce fichier dit où en est le projet. Il est tenu par le chef de projet (Isaac, assisté d'un agent IA) et mis à jour à chaque session de suivi et après chaque comité technique.

L'agent ne connaît du projet que ce qui est écrit dans le dépôt. **Ce qui se décide à l'oral doit être noté ici**, dans le journal des décisions.

Références : [cahier des charges](CAHIER_DES_CHARGES.md), [répartition](REPARTITION_EQUIPES.md).

## Échéance

**Premier APK partagé entre membres : vendredi 8 janvier 2027 au plus tard.** Il reste 37 jours.

| Contenu de l'APK | Lots |
|------------------|------|
| **Minimum** : chat général et messages privés chiffrés, en Bluetooth direct et par Internet, sur Android | L0, L1, L2 |
| **Cible** : en plus, le relais multi-sauts, la bascule automatique entre les chemins, les lieux IAI, la modération (signalement, bannissement, backoffice) | L3, L4, L5, L7 |

Les images, les fichiers, iOS et la PWA viennent après le 8 janvier.

Hypothèse de planification, décidée par Isaac : chacun est disponible à plein temps, sans interruption.

## Calendrier

| Du | Au | Lot | Qui | Validé par |
|----|----|-----|-----|-----------|
| mer. 2 déc. | ven. 11 déc. | L0 Fondations | Tous | Comité technique : gel des interfaces |
| sam. 12 déc. | mar. 22 déc. | L1 Bluetooth direct | Radio et mesh, App | QA |
| sam. 12 déc. | mar. 22 déc. | L2 Relais Internet | Isaac, App | QA |
| sam. 12 déc. | mar. 29 déc. | L5 Lieux IAI | App, Ali, Josué | QA |
| mer. 23 déc. | dim. 3 janv. | L3 Multi-sauts | Radio et mesh | QA |
| mer. 23 déc. | dim. 3 janv. | L4 Jonction des chemins | Freeze, Isaac, App | QA |
| mer. 23 déc. | dim. 3 janv. | L7 Modération et backoffice | Isaac, Personnes 4 et 5, Josué, App | QA |
| lun. 4 janv. | jeu. 7 janv. | Gel des fonctions, essais sur téléphones, correctifs | Tous | QA |
| ven. 8 janv. | | **APK partagé** | Isaac | |

L7 dépend de L2 et de deux livrables de L5, dus le 22 décembre : le format des directives (Ali), leur vérification et `tools/admin_sign` (Josué).

### Points de contrôle

À chaque date, on applique la règle sans rediscuter.

| Date | On vérifie | Si ce n'est pas fait |
|------|------------|----------------------|
| ven. 11 déc. | Deux Android s'échangent des octets en Bluetooth | Freeze rejoint Benito sur la radio. Le multi-sauts (L3) sort de l'APK |
| ven. 11 déc. | Format de paquet et `sign` / `verify` livrés | L1 et L2 ne démarrent pas. Tout le pôle Protocole et sécurité s'y met |
| mar. 22 déc. | L1 validé sur deux téléphones, Wi-Fi coupé | Le multi-sauts (L3) sort de l'APK. Le pôle mesh finit L1 |
| mar. 22 déc. | L2 validé : message privé livré par Internet | La Personne 4 et l'Adjoint 1 renforcent Isaac. La modération (L7) et la bascule automatique (L4) sortent de l'APK |
| mar. 29 déc. | L5 validé : un lieu envoyé et affiché hors ligne | Les lieux sortent de l'APK |
| mar. 29 déc. | Un bannissement signé avec `tools/admin_sign` est refusé par le serveur et par l'app | La modération sort de l'APK. Isaac revient sur la passerelle |
| dim. 3 janv. | L3, L4 et L7 validés | Ce qui n'est pas validé est désactivé dans l'APK. Sans backoffice validé, on bannit avec `tools/admin_sign` |
| jeu. 7 janv. | La QA a rejoué le scénario complet sur de vrais téléphones | On ne partage que ce qu'elle a validé |

Ordre de coupe en cas de retard : d'abord la modération, puis les lieux, puis la bascule automatique, puis le multi-sauts. La modération part en premier parce que cet APK circule entre membres connus, et que la couper rend Isaac à la passerelle. Le minimum (L1 et L2) ne se coupe pas.

## Où on en est

**Lot en cours : L0 (fondations). Il n'a pas commencé côté code.**

État vérifié du dépôt le 2 décembre :

- Les trois packages (`core_protocol`, `crypto_engine`, `mesh_transport`) compilent. Chacun a un seul test, et les trois passent.
- `CryptoEngine` est un placeholder : aucun chiffrement réel.
- `Packet` est en JSON, sans identifiant de message.
- L'app affiche un écran d'accueil, sans chat.
- Il n'y a pas encore de serveur, de plugin Bluetooth, de CI, ni de maquettes dans le dépôt.
- Le cahier des charges et la répartition sont écrits, pas encore tous commités ni poussés.

## Actions en cours

| # | Action | Qui | Pour quand | État |
|---|--------|-----|-----------|------|
| A1 | Pousser le commit en attente, commiter les docs du 2 décembre | Isaac | jeu. 3 déc. | À faire |
| A2 | Présenter le cahier, la répartition et ce calendrier aux leads | Isaac | ven. 4 déc. | À faire |
| A3 | Tenir le premier comité technique | Isaac | ven. 4 déc. | À faire |
| A4 | Mettre un nom sur Adjoint 1, Adjoint 2 et les Personnes 1 à 7 | Isaac, Boris | ven. 4 déc. | À faire |
| A5 | Savoir qui a un Mac et un iPhone | Isaac | ven. 4 déc. | À faire |
| A6 | Réunir au moins trois téléphones Android pour les essais | Isaac, Benito | mar. 8 déc. | À faire |
| A7 | Décider où tourne le serveur et qui paie | Isaac | ven. 11 déc. | À faire |

## Lot L0 — livrables

Fin du lot : vendredi 11 décembre. Critère : tests verts, et deux Android s'échangent des octets en Bluetooth.

| Livrable | Qui | Pour le | État |
|----------|-----|---------|------|
| `Packet` v1 binaire, avec `messageId` | Ali | dim. 6 déc. | À faire |
| Octets signés et chiffrés définis | Ali | dim. 6 déc. | À faire |
| Vecteurs de test dans un fichier JSON commun | Ali | dim. 6 déc. | À faire |
| Fragmentation et réassemblage | Ali | ven. 11 déc. | À faire |
| `docs/PROTOCOLE.md` | Ali | ven. 11 déc. | À faire |
| CI des packages (`dart analyze`, `dart test`, compilation web) | Ali | ven. 11 déc. | À faire |
| Contrat `CryptoEngine` à deux clés | Josué | dim. 6 déc. | À faire |
| `sign` et `verify` | Josué | mar. 8 déc. | À faire |
| `encrypt` et `decrypt` | Josué | ven. 11 déc. | À faire |
| Modèle de menaces, une page | Josué | ven. 11 déc. | À faire |
| Simulateur de réseau (chaîne, perte, latence) | Freeze | mar. 8 déc. | À faire |
| Essai radio : deux Android s'échangent des octets | Benito | mar. 8 déc. | À faire |
| Page « pile Bluetooth » | Benito | ven. 11 déc. | À faire |
| Contrat entre le routeur et le serveur, une page | Isaac, Freeze | dim. 6 déc. | À faire |
| Pile du serveur confirmée, contrat d'API écrit | Isaac | dim. 6 déc. | À faire |
| Squelette du serveur déployé | Isaac | ven. 11 déc. | À faire |
| Maquettes du chat général et privé | Boris | dim. 6 déc. | À faire |
| Architecture de l'app, écrans sur données factices | Adjoint 1, Adjoint 2 | ven. 11 déc. | À faire |
| Gel des interfaces | Comité technique | ven. 11 déc. | À faire |

Ordre : Ali sort le format, puis Josué sort `sign` et `verify`. Benito, Isaac et Boris n'attendent personne.

## État des lots

| Lot | Contenu | Fin prévue | État |
|-----|---------|-----------|------|
| L0 | Fondations | 11 déc. | À démarrer |
| L1 | Bluetooth direct | 22 déc. | Pas commencé |
| L2 | Relais Internet | 22 déc. | Pas commencé |
| L5 | Lieux IAI | 29 déc. | Pas commencé |
| L3 | Multi-sauts | 3 janv. | Pas commencé |
| L4 | Jonction des chemins | 3 janv. | Pas commencé |
| L7 | Modération et backoffice | 3 janv. | Pas commencé |
| | **Jalon 1 — APK partagé** | **8 janv.** | |
| L6 | Images et fichiers | À fixer | Pas commencé |
| L8 | iOS | À fixer | Pas commencé |
| | **Jalon 2 — produit complet sur mobile** | À fixer | |
| L9 | PWA | À fixer | Pas commencé |

## Décisions à prendre

Ce sont celles du §10 du cahier.

| # | Décision | Qui | Pour quand | État |
|---|----------|-----|-----------|------|
| 1 | Mettre un nom sur Adjoint 1, Adjoint 2 et les Personnes 1 à 7 | Isaac, Boris | 4 déc. | Ouverte |
| 2 | Date du premier comité technique | Isaac | 4 déc. | Ouverte |
| 3 | Matériel : téléphones Android, Mac, iPhone | Isaac | 8 déc. | Ouverte |
| 4 | Pile Bluetooth | Freeze, Benito | 11 déc. | Ouverte |
| 5 | Pile et hébergement du serveur : qui paie, où il tourne | Isaac | 11 déc. | Ouverte |
| 6 | Distribution de l'app pendant les essais | | | **Prise : fichier APK partagé entre membres** |
| 7 | Clé admin : qui la détient, comment on la renouvelle | Ali, Josué | 11 déc. | Ouverte |
| 8 | Charte du chat général | Boris, Isaac | 22 déc. | Ouverte |
| 9 | Identité sur la PWA | Comité technique | Avant L9 | Ouverte |

## À confirmer au premier comité technique

Ces choix sont écrits dans le cahier. Ils viennent de l'agent et ont été acceptés par Isaac, mais les leads concernés ne les ont pas encore vus.

| Choix | Lead concerné |
|-------|---------------|
| Leads : Ali pour Protocole et sécurité, Freeze pour Radio et mesh | Ali, Josué, Freeze, Benito |
| Partage entre Ali (format, fichiers, clés des contacts) et Josué (crypto, clé admin) | Ali, Josué |
| Placement des Personnes 1 à 7 : quatre sous Boris, trois sous Isaac | Boris |
| Calendrier, points de contrôle et ordre de coupe | Tous |
| Radio écrite en natif (Kotlin, puis Swift) dans un plugin séparé | Freeze, Benito |
| Format de paquet binaire, `ttl` exclu des octets signés | Ali |
| Schéma de chiffrement : clé éphémère par message | Josué |
| Pas de fichier complet en multi-sauts | Freeze, Ali |
| Chat général : une seule salle, passerelle vers le serveur | Freeze, Isaac |
| Backoffice en Flutter web, signature des directives sur le poste de l'admin | Isaac, Josué |
| Pas d'ouverture au public avant L7 | Boris |

## Journal des décisions

Une ligne par décision. On n'efface pas : une décision annulée reçoit une nouvelle ligne.

| Date | Décision | Par |
|------|----------|-----|
| 2 déc. 2026 | Le Bluetooth est le premier chemin. Internet est un repli, via un serveur | Isaac |
| 2 déc. 2026 | Chat général ouvert à tous, modéré par un backoffice | Isaac |
| 2 déc. 2026 | Messages privés, fichiers, images et lieux IAI sont dans le périmètre | Isaac |
| 2 déc. 2026 | Les lieux sont ceux d'IAI, gérés par les admins, sans GPS | Isaac |
| 2 déc. 2026 | Le serveur est en Python | Isaac |
| 2 déc. 2026 | Flutter pour Android, iOS et la PWA. La PWA fonctionne par Internet seul | Isaac |
| 2 déc. 2026 | Organisation en cinq pôles | Isaac |
| 2 déc. 2026 | Protocole et sécurité : Ali et Josué | Isaac |
| 2 déc. 2026 | Radio et mesh : Benito, Freeze et Isaac | Isaac |
| 2 déc. 2026 | Serveur et admin : Isaac | Isaac |
| 2 déc. 2026 | App : Boris (lead et designer), avec deux adjoints. Pas de poste de designer | Isaac |
| 2 déc. 2026 | Chef de projet : Isaac, assisté d'un agent IA | Isaac |
| 2 déc. 2026 | Premier APK partagé entre membres le 8 janvier 2027 au plus tard | Isaac |
| 2 déc. 2026 | Les personnes sans nom s'appellent Adjoint 1, Adjoint 2 et Personne 1 à 7, réparties sous Boris et sous Isaac | Isaac |
| 2 déc. 2026 | On planifie sans tenir compte des disponibilités : chacun est supposé disponible à plein temps | Isaac |
| 2 déc. 2026 | La modération (L7) entre dans l'APK du 8 janvier. Isaac la porte | Isaac |
