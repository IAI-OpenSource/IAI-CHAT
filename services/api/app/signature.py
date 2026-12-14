class SignatureNonDisponible(Exception):
    """Le format signé et verify ne sont pas encore livrés."""


def verifier_signature(entete: bytes) -> None:
    """Point unique de vérification. Les routes l'appellent, elles ne la réécrivent pas.

    Ali livre les octets signés, Josué livre verify. On branche les deux ici,
    ensuite Ali ou Josué relit cette fonction.
    """
    del entete
    raise SignatureNonDisponible
