import 'dart:typed_data';

/// Local identity with separate signing and key-exchange key pairs.
///
/// Private key bytes must never leave secure storage or this process.
class IdentityKeyPair {
  /// Creates an [IdentityKeyPair] from raw 32-byte key material.
  const IdentityKeyPair({
    required this.signingPublicKey,
    required this.signingPrivateKey,
    required this.exchangePublicKey,
    required this.exchangePrivateKey,
  });

  /// Ed25519 public key (32 bytes) used for identity and signature checks.
  final Uint8List signingPublicKey;

  /// Ed25519 private seed (32 bytes) used to sign outgoing payloads.
  final Uint8List signingPrivateKey;

  /// X25519 public key (32 bytes) used for Diffie-Hellman key exchange.
  final Uint8List exchangePublicKey;

  /// X25519 private key (32 bytes) used to derive message encryption keys.
  final Uint8List exchangePrivateKey;
}
