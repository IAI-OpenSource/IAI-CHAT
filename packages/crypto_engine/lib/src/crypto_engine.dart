import 'dart:typed_data';

import 'key_pair.dart';

/// Cryptographic contract consumed by protocol and UI layers.
///
/// Identities separate Ed25519 signing keys from X25519 key-exchange keys.
abstract class CryptoEngine {
  /// Generates a fresh Ed25519 and X25519 [IdentityKeyPair].
  Future<IdentityKeyPair> generateIdentity();

  /// Returns a short hex fingerprint of [publicKey] for QR or in-person checks.
  String fingerprint(Uint8List publicKey);

  /// Encrypts [plaintext] for [recipientPublicKey] on behalf of [sender].
  ///
  /// Uses an ephemeral X25519 key pair per message and authenticated encryption.
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required Uint8List recipientPublicKey,
    required IdentityKeyPair sender,
  });

  /// Decrypts [ciphertext] from [senderPublicKey] for [recipient].
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required Uint8List senderPublicKey,
    required IdentityKeyPair recipient,
  });

  /// Signs [data] with [signer]'s Ed25519 private key.
  Future<Uint8List> sign({
    required Uint8List data,
    required IdentityKeyPair signer,
  });

  /// Verifies [signature] for [data] against [publicKey].
  Future<bool> verify({
    required Uint8List data,
    required Uint8List signature,
    required Uint8List publicKey,
  });
}

/// Placeholder implementation so the package compiles before wiring crypto.
class UnimplementedCryptoEngine implements CryptoEngine {
  @override
  Future<IdentityKeyPair> generateIdentity() =>
      throw UnimplementedError('Crypto team: wire libsodium / cryptography');

  @override
  String fingerprint(Uint8List publicKey) =>
      throw UnimplementedError('Crypto team: wire fingerprint');

  @override
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required Uint8List recipientPublicKey,
    required IdentityKeyPair sender,
  }) =>
      throw UnimplementedError('Crypto team: wire encrypt');

  @override
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required Uint8List senderPublicKey,
    required IdentityKeyPair recipient,
  }) =>
      throw UnimplementedError('Crypto team: wire decrypt');

  @override
  Future<Uint8List> sign({
    required Uint8List data,
    required IdentityKeyPair signer,
  }) =>
      throw UnimplementedError('Crypto team: wire sign');

  @override
  Future<bool> verify({
    required Uint8List data,
    required Uint8List signature,
    required Uint8List publicKey,
  }) =>
      throw UnimplementedError('Crypto team: wire verify');
}
