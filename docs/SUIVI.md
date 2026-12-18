# Suivi — IAI-CHAT

Dernière mise à jour : 18 décembre 2026.

Ce fichier dit où en est le projet. Il est tenu par le chef de projet (Isaac) et mis à jour à chaque session de suivi et après chaque comité technique.

L'agent ne connaît du projet que ce qui est écrit dans le dépôt. **Ce qui se décide à l'oral doit être noté ici**, dans le journal des décisions.

Références : [cahier des charges](CAHIER_DES_CHARGES.md), [répartition](REPARTITION_EQUIPES.md).

## Échéance

**Premier APK partagé entre membres : vendredi 8 janvier 2027 au plus tard.** Au 18 décembre, il reste 21 jours.

| Contenu de l'APK | Lots |
|------------------|------|
| **Ce qu'on vise** : chat général et messages privés chiffrés, en Bluetooth direct et par Internet, sur Android | L0, L1, L2 |
| **Si L1 et L2 sont validés le 28 décembre** : la bascule automatique entre les deux chemins | L4 |

Le multi-sauts, les lieux, la modération, le backoffice, les images, les fichiers, iOS et la PWA viennent après le 8 janvier. Le calendrier du 2 décembre est caduc : L0 devait finir le 11 décembre et rien n'est dans le dépôt.

Hypothèse de planification, décidée par Isaac : chacun est disponible à plein temps, sans interruption.

## Calendrier

Repris le 14 décembre. On démarre L0 aujourd'hui.

| Du | Au | Lot | Qui | Validé par |
|----|----|-----|-----|-----------|
| lun. 14 déc. | ven. 18 déc. | L0 Fondations | Tous | Gel des interfaces, vendredi |
| sam. 19 déc. | dim. 28 déc. | L1 Bluetooth direct | Radio et mesh, App | QA |
| sam. 19 déc. | dim. 28 déc. | L2 Relais Internet | Routes assignées, App | QA |
| lun. 29 déc. | dim. 3 janv. | L4 Jonction, seulement si L1 et L2 sont validés | Freeze, Isaac, Boris | QA |
| lun. 4 janv. | jeu. 7 janv. | Essais sur téléphones, correctifs | Tous | QA |
| ven. 8 janv. | | **APK partagé** | Isaac | |

« QA » : la QA n'a pas de titulaire. Le lot est rejoué sur de vrais téléphones par un membre d'un autre pôle, désigné par Isaac.

### Points de contrôle

À chaque date, on applique la règle sans rediscuter.

| Date | On vérifie | Si ce n'est pas fait |
|------|------------|----------------------|
| ven. 18 déc. | Deux Android s'échangent des octets en Bluetooth | Freeze rejoint Benito sur la radio |
| ven. 18 déc. | Format de paquet et `sign` / `verify` livrés | Ali et Josué y restent. La radio, les maquettes et les routes continuent |
| dim. 28 déc. | L1 validé sur deux téléphones, Wi-Fi coupé | L4 sort de l'APK. Le pôle mesh finit L1 |
| dim. 28 déc. | L2 validé : message privé livré par Internet | L4 sort de l'APK. Toute l'équipe de l'API reste sur ses routes |
| jeu. 7 janv. | Le scénario a été rejoué sur de vrais téléphones | On ne partage que ce qui a été validé |

L'APK du 8 janvier contient L1, L2, et L4 si les deux premiers sont validés le 28 décembre. L1 et L2 ne se coupent pas : si un seul des deux est prêt, l'APK part avec celui-là.

## Où on en est

**Lot en cours : L0 (fondations), repris le 14 décembre, fin prévue le 18.** La branche de travail est `Dev`. `main` n'a pas bougé depuis le 14 décembre.

Constaté sur `Dev` le 18 décembre :

- Squelette du serveur mergé (PR #2). `GET /sante` répond. Les quatre routes répondent `501`. La mémoire est dans le processus, sans base. `packages/relay_client` appelle déjà ces routes.
- Le contrat est écrit : `docs/CONTRAT_ROUTEUR_SERVEUR.md`. Freeze ne l'a pas encore validé.
- `services/api/app/signature.py` refuse tout. Elle attend les octets signés d'Ali et `verify` de Josué.
- L'app a `ChatFacade` et une liste factice des conversations, avec historique sur le téléphone (PR #3). Pas de fil de discussion. Pas de maquettes dans le dépôt.
- `packages/ble_radio` mergé (PR #5) ne fait qu'annoncer la version d'Android. L'essai radio est la [PR #6](https://github.com/IAI-OpenSource/IAI-CHAT/pull/6), ouverte : le service GATT est dedans, le log de deux téléphones n'y est pas.
- `Packet` est toujours en JSON, sans `messageId`. `CryptoEngine` ne chiffre pas. Le simulateur de Freeze n'a pas changé. Pas de CI. Pas de `docs/PROTOCOLE.md`.

Les deux points de contrôle du 18 décembre ne sont pas atteints dans le dépôt. L'échange Bluetooth n'a pas de log. Le format de paquet et `sign` / `verify` ne sont pas livrés. La règle du tableau s'applique : Freeze rejoint Benito sur la radio ; Ali et Josué restent sur le format et les signatures. La radio, les maquettes et les routes continuent.

## Actions en cours

« Non confirmé » : la date est passée et rien dans le dépôt ne dit si c'est fait.

| # | Action | Qui | Pour quand | État |
|---|--------|-----|-----------|------|
| A1 | Pousser le commit en attente, commiter les docs du 2 décembre | Isaac | jeu. 3 déc. | Fait |
| A2 | Présenter le cahier, la répartition et le calendrier aux leads | Isaac | ven. 4 déc. | Non confirmé |
| A3 | Tenir le premier comité technique | Isaac | ven. 4 déc. | Non confirmé |
| A4 | Mettre un nom sur chaque membre de l'équipe | Isaac | ven. 4 déc. | Fait le 13 déc. : onze personnes nommées |
| A5 | Savoir qui a un Mac et un iPhone | Isaac | ven. 4 déc. | Non confirmé |
| A6 | Réunir au moins trois téléphones Android pour les essais | Isaac, Benito | mar. 8 déc. | Non confirmé |
| A7 | Décider où tourne le serveur et qui paie | Isaac | ven. 11 déc. | Non confirmé |
| A8 | Recaler le calendrier | Isaac | lun. 14 déc. | Fait : calendrier repris ci-dessus |
| A9 | Mettre un nom sur chaque route de l'API | Isaac | lun. 14 déc. | Fait : tirage au sort, voir la répartition |
| A10 | Dire qui tient la QA, ou confirmer qu'elle tourne entre les pôles | Isaac | mar. 15 déc. | À faire |
| A11 | Squelette du serveur qui tourne, avec la vérification de signature | Isaac | ven. 18 déc. | Squelette mergé sur `Dev` (PR #2), pas déployé. Signature en attente d'Ali et Josué |

## Lot L0 — livrables

Fin du lot : vendredi 18 décembre. Critère : tests verts, et deux Android s'échangent des octets en Bluetooth.

Les dates du 6 et du 11 décembre sont annulées. Ce tableau ne compte que ce qui est sur `Dev` ou dans une PR ouverte.

| Livrable | Qui | Pour le | État |
|----------|-----|---------|------|
| `Packet` v1 binaire, avec `messageId` | Ali | mer. 16 déc. | À faire |
| Octets signés et chiffrés définis | Ali | mer. 16 déc. | À faire |
| Vecteurs de test dans un fichier JSON commun | Ali | mer. 16 déc. | À faire |
| Fragmentation et réassemblage | Ali | ven. 18 déc. | À faire |
| `docs/PROTOCOLE.md` | Ali | ven. 18 déc. | À faire |
| CI des packages (`dart analyze`, `dart test`, compilation web) | Ali | ven. 18 déc. | À faire |
| Contrat `CryptoEngine` à deux clés | Josué | mer. 16 déc. | À faire |
| `sign` et `verify` | Josué | jeu. 17 déc. | À faire |
| `encrypt` et `decrypt` | Josué | ven. 18 déc. | À faire |
| Modèle de menaces, une page | Josué | ven. 18 déc. | À faire |
| Simulateur de réseau (chaîne, perte, latence) | Freeze | jeu. 17 déc. | À faire |
| Essai radio : deux Android s'échangent des octets | Benito | jeu. 17 déc. | PR #6 ouverte, pas mergée. Log des deux téléphones absent |
| Page « pile Bluetooth » | Benito | ven. 18 déc. | À faire |
| Noms sur les quatre routes, squelette du serveur | Isaac | ven. 18 déc. | Noms posés. Squelette mergé (PR #2). Contrat écrit, pas validé par Freeze |
| Vérification de signature côté serveur | Isaac | ven. 18 déc. | En attente d'Ali et Josué |
| Maquettes du chat général et privé | Boris | mer. 16 déc. | Pas dans le dépôt |
| Architecture de l'app, interface entre les écrans et le routeur | Isaac | ven. 18 déc. | `ChatFacade` sur `Dev` (PR #3) |
| Écrans du chat sur données factices | Boris | ven. 18 déc. | Liste factice des conversations sur `Dev`. Fil de discussion pas écrit |
| Gel des interfaces | Comité technique | ven. 18 déc. | À faire |

Ordre : Ali sort le format, puis Josué sort `sign` et `verify`. Benito, Isaac et Boris n'attendent personne.

## État des lots

| Lot | Contenu | Fin prévue | État |
|-----|---------|-----------|------|
| L0 | Fondations | 18 déc. | Partiel sur `Dev`. Les deux critères du jour ne sont pas atteints |
| L1 | Bluetooth direct | 28 déc. | Squelette du plugin mergé. L'essai sur deux téléphones n'est pas validé |
| L2 | Relais Internet | 28 déc. | Contrat et client HTTP sur `Dev`. Les routes répondent encore `501` |
| L4 | Jonction des deux chemins, si L1 et L2 sont validés | 3 janv. | Pas commencé |
| | **Jalon 1 — APK partagé** | **8 janv.** | |
| L3 | Multi-sauts | Après le 8 janv. | Pas commencé |
| L5 | Lieux IAI | Après le 8 janv. | Pas commencé |
| L7 | Modération et backoffice | Après le 8 janv. | Pas commencé |
| L6 | Images et fichiers | À fixer | Pas commencé |
| L8 | iOS | À fixer | Pas commencé |
| | **Jalon 2 — produit complet sur mobile** | À fixer | |
| L9 | PWA | À fixer | Pas commencé |

## Décisions à prendre

Ce sont celles du §10 du cahier.

| # | Décision | Qui | Pour quand | État |
|---|----------|-----|-----------|------|
| 1 | Dire qui tient la QA. Les routes sont attribuées | Isaac | 15 déc. | Noms tirés au sort le 14 déc. QA encore ouverte |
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
| Partage de l'app : Boris fait le design et les écrans, Isaac l'architecture et le branchement | Boris |
| L'équipe de l'API ne code que les routes qu'Isaac assigne. Le backoffice n'est pas dans l'APK du 8 janvier | Isaac |
| QA sans titulaire : chaque lot rejoué par un membre d'un autre pôle | Tous |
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
| 13 déc. 2026 | L'équipe compte onze personnes : Ali, Josué, Freeze, Benito, Isaac, Boris, Olivier, Mawaki, Phanuel, Beni et Renel. Annule les adjoints et les Personnes 1 à 7 du 2 décembre | Isaac |
| 13 déc. 2026 | Olivier, Mawaki, Phanuel, Beni et Renel travaillent sur l'API, dirigés par Isaac. Annule « Serveur et admin : Isaac » seul | Isaac |
| 13 déc. 2026 | Isaac travaille aussi sur l'app mobile, avec Boris | Isaac |
| 14 déc. 2026 | L'équipe de l'API ne code que les routes qu'Isaac assigne, rien d'autre. Annule le découpage en cinq postes | Isaac |
| 14 déc. 2026 | On reprend le travail le 14 décembre. Le calendrier du 2 décembre est caduc | Isaac |
| 14 déc. 2026 | L'APK du 8 janvier vise L1 et L2. L4 seulement si les deux sont validés le 28 décembre. L3, L5 et L7 passent après | Conséquence du retard. Isaac peut remettre un lot dans l'APK |
| 14 déc. 2026 | Routes tirées au sort : Renel inscrit, Phanuel dépose, Beni retire, Mawaki pousse, Olivier expire les messages | Isaac |
