"""Mémoire partagée du squelette. Ce n'est pas la base de données.

Renel, Phanuel, Beni, Mawaki et Olivier lisent et écrivent ici.
Personne n'ajoute PostgreSQL dans sa route : Isaac remplacera ce module.
"""

from datetime import datetime


TAILLE_MAX_OCTETS = 65_536

# cle_publique en base64 -> jeton de notification. Renel.
identites: dict[str, str] = {}


class MessageEnAttente:
    def __init__(self, octets: str, expire_le: datetime) -> None:
        # octets reste du base64. On ne le décode pas pour lire le message.
        self.octets = octets
        self.expire_le = expire_le


# peer_id en hexadécimal -> messages. Phanuel écrit, Beni lit et vide.
boites: dict[str, list[MessageEnAttente]] = {}

# peer_id -> sockets ouvertes. Mawaki.
connexions: dict[str, list] = {}


def retirer_expires(peer_id: str, maintenant: datetime) -> None:
    """Olivier remplace ce corps. Phanuel et Beni l'appellent."""
    del peer_id, maintenant


def pousser(peer_id: str, octets: str) -> None:
    """Mawaki remplace ce corps. Phanuel l'appelle après avoir stocké."""
    del peer_id, octets
