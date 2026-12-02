# crypto_engine

Contrats E2EE pour IAI-CHAT (clés, chiffrement, signatures, empreinte).

**Pôle :** Protocole et sécurité — **review obligatoire par l’autre membre du pôle**.

## Règles

- Libs auditées uniquement (`cryptography`, libsodium, …)
- Pas d’algorithme maison
- Garder l’interface `CryptoEngine` stable pour l’UI

## État

`UnimplementedCryptoEngine` est un placeholder compilable.
Remplacer par une vraie implémentation dès la semaine 2.
