# Modèle de menaces - IAI-CHAT

Ce document décrit, pour chaque acteur hors-confiance ou semi-confiant, ce qu'il **voit**, ce qu'il **peut tenter**, et les **protections** mises en place par `crypto_engine` et le protocole.

## Hypothèses de base

- Chaque utilisateur possède une identité locale à deux clés : **Ed25519** (signature) et **X25519** (échange de clés).
- Les clés privées ne quittent jamais le stockage sécurisé du téléphone.
- La clé privée d'administration n'est **jamais** embarquée dans l'application ni dans le dépôt ; seule sa clé publique y figure.
- Le chiffrement de bout en bout utilise une clé éphémère X25519 par message, HKDF-SHA256 et XChaCha20-Poly1305 avec données associées (`aad` liant clé éphémère, expéditeur et destinataire).

## Matrice des acteurs

| Acteur | Ce qu'il voit | Ce qu'il peut tenter | Contre-mesure |
|--------|---------------|----------------------|---------------|
| **Relais mesh** (téléphone intermédiaire Bluetooth) | En-tête du paquet (`senderId`, `recipientId`, `seq`, `ttl`, taille), charge chiffrée pour les messages privés, texte en clair sur le canal général | Lire un message privé, modifier un octet du message, usurper un expéditeur, inonder le réseau | Chiffrement E2EE (seul le destinataire déchiffre) ; authentification AEAD (`SecretBoxAuthenticationError` si altération) ; signature Ed25519 vérifiée avant relais ; cache anti-doublons, `ttl` et limite de débit |
| **Serveur relais** (chemin Internet) | Métadonnées de routage (`senderId`, `recipientId`, horodatage, adresse IP), messages du canal public, directives admin déjà signées | Lire les messages privés, falsifier un message privé ou public, modifier une directive admin | Messages privés chiffrés E2EE (clé éphémère par message) ; signatures Ed25519 vérifiées côté client ; directives admin vérifiées contre la clé publique embarquée |
| **Utilisateur banni** | Paquets diffusés à portée radio ou sur le canal public tant qu'il écoute | Continuer à émettre, rejouer d'anciens paquets, créer de nouvelles identités pour contourner le blocage | Rejet local et au relais des paquets dont `senderId` figure dans la directive de bannissement active ; contrôle de signature et de numéro de séquence |
| **Faux administrateur** (attaquant se faisant passer pour l'admin) | Clé publique d'admin embarquée dans l'app, directives admin passées | Forger une directive de bannissement, rejouer une ancienne directive (annuler un débannissement), tronquer ou altérer une directive | Signature Ed25519 obligatoire vérifiée avec la clé publique d'admin embarquée ; numéro de **version strictement croissant** et **date d'expiration** (anti-rejeu) |

## Hors périmètre (limites assumées au MVP)

- **Métadonnées** : un relais ou le serveur voit qui parle à qui et quand (pas de routage en oignon au MVP).
- **Canal général** : public et non chiffré confidentiellement ; seule l'authenticité de l'expéditeur est garantie par signature.
- **Compromission du terminal** : si le téléphone d'un pair est compromis, ses clés locales et ses messages déchiffrés sont exposés.
