import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

import 'crypto_engine.dart';
import 'key_pair.dart';

/// Production [CryptoEngine] using Ed25519, X25519, HKDF-SHA256, and XChaCha20-Poly1305.
class RealCryptoEngine implements CryptoEngine {
  /// Creates a [RealCryptoEngine] with optional algorithm overrides for tests.
  RealCryptoEngine({
    Ed25519? ed25519,
    X25519? x25519,
    Hkdf? hkdf,
    Xchacha20? aead,
  })  : _ed25519 = ed25519 ?? Ed25519(),
        _x25519 = x25519 ?? X25519(),
        _hkdf = hkdf ?? Hkdf(hmac: Hmac.sha256(), outputLength: 32),
        _aead = aead ?? Xchacha20.poly1305Aead();

  static const int _keyLength = 32;
  static const int _signatureLength = 64;
  static final Uint8List _kdfInfo =
      Uint8List.fromList(utf8.encode('iai-chat-e2ee-v1'));

  final Ed25519 _ed25519;
  final X25519 _x25519;
  final Hkdf _hkdf;
  final Xchacha20 _aead;

  @override
  Future<IdentityKeyPair> generateIdentity() async {
    final signingPair = await (await _ed25519.newKeyPair()).extract();
    final exchangePair = await (await _x25519.newKeyPair()).extract();

    return IdentityKeyPair(
      signingPublicKey: Uint8List.fromList(signingPair.publicKey.bytes),
      signingPrivateKey: Uint8List.fromList(signingPair.bytes),
      exchangePublicKey: Uint8List.fromList(exchangePair.publicKey.bytes),
      exchangePrivateKey: Uint8List.fromList(exchangePair.bytes),
    );
  }

  @override
  String fingerprint(Uint8List publicKey) {
    final digest = crypto.sha256.convert(publicKey);
    return digest.bytes
        .take(8)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  @override
  Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required Uint8List recipientPublicKey,
    required IdentityKeyPair sender,
  }) async {
    _requireKeyLength(recipientPublicKey, 'recipientPublicKey');
    _requireKeyLength(sender.exchangePublicKey, 'sender.exchangePublicKey');

    final ephemeralPair = await _x25519.newKeyPair();
    final ephemeralPublicKey = await ephemeralPair.extractPublicKey();
    final symmetricKey = await _deriveMessageKey(
      localKeyPair: ephemeralPair,
      remotePublicKeyBytes: recipientPublicKey,
      ephemeralPublicKeyBytes: ephemeralPublicKey.bytes,
    );

    final aad = _buildAad(
      ephemeralPublicKey: ephemeralPublicKey.bytes,
      senderPublicKey: sender.exchangePublicKey,
      recipientPublicKey: recipientPublicKey,
    );
    final box = await _aead.encrypt(
      plaintext,
      secretKey: symmetricKey,
      aad: aad,
    );

    return Uint8List.fromList([
      ...ephemeralPublicKey.bytes,
      ...box.concatenation(),
    ]);
  }

  @override
  Future<Uint8List> decrypt({
    required Uint8List ciphertext,
    required Uint8List senderPublicKey,
    required IdentityKeyPair recipient,
  }) async {
    _requireKeyLength(senderPublicKey, 'senderPublicKey');
    _requireKeyLength(
      recipient.exchangePrivateKey,
      'recipient.exchangePrivateKey',
    );
    _requireKeyLength(
      recipient.exchangePublicKey,
      'recipient.exchangePublicKey',
    );
    final minLength =
        _keyLength + _aead.nonceLength + _aead.macAlgorithm.macLength;
    if (ciphertext.length < minLength) {
      throw FormatException(
        'Ciphertext too short: ${ciphertext.length} bytes',
      );
    }

    final ephemeralPublicKey = Uint8List.sublistView(ciphertext, 0, _keyLength);
    final boxBytes = Uint8List.sublistView(ciphertext, _keyLength);
    final box = SecretBox.fromConcatenation(
      boxBytes,
      nonceLength: _aead.nonceLength,
      macLength: _aead.macAlgorithm.macLength,
      copy: false,
    );

    final recipientKeyPair = SimpleKeyPairData(
      recipient.exchangePrivateKey,
      publicKey: SimplePublicKey(
        recipient.exchangePublicKey,
        type: KeyPairType.x25519,
      ),
      type: KeyPairType.x25519,
    );
    final symmetricKey = await _deriveMessageKey(
      localKeyPair: recipientKeyPair,
      remotePublicKeyBytes: ephemeralPublicKey,
      ephemeralPublicKeyBytes: ephemeralPublicKey,
    );

    final aad = _buildAad(
      ephemeralPublicKey: ephemeralPublicKey,
      senderPublicKey: senderPublicKey,
      recipientPublicKey: recipient.exchangePublicKey,
    );
    final plaintext = await _aead.decrypt(
      box,
      secretKey: symmetricKey,
      aad: aad,
    );
    return Uint8List.fromList(plaintext);
  }

  @override
  Future<Uint8List> sign({
    required Uint8List data,
    required IdentityKeyPair signer,
  }) async {
    _requireKeyLength(signer.signingPrivateKey, 'signer.signingPrivateKey');
    _requireKeyLength(signer.signingPublicKey, 'signer.signingPublicKey');
    final keyPair = SimpleKeyPairData(
      signer.signingPrivateKey,
      publicKey: SimplePublicKey(
        signer.signingPublicKey,
        type: KeyPairType.ed25519,
      ),
      type: KeyPairType.ed25519,
    );
    final result = await _ed25519.sign(data, keyPair: keyPair);
    return Uint8List.fromList(result.bytes);
  }

  @override
  Future<bool> verify({
    required Uint8List data,
    required Uint8List signature,
    required Uint8List publicKey,
  }) async {
    if (signature.length != _signatureLength || publicKey.length != _keyLength) {
      return false;
    }
    return _ed25519.verify(
      data,
      signature: Signature(
        signature,
        publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519),
      ),
    );
  }

  Future<SecretKeyData> _deriveMessageKey({
    required KeyPair localKeyPair,
    required List<int> remotePublicKeyBytes,
    required List<int> ephemeralPublicKeyBytes,
  }) async {
    final sharedSecret = await _x25519.sharedSecretKey(
      keyPair: localKeyPair,
      remotePublicKey: SimplePublicKey(
        remotePublicKeyBytes,
        type: KeyPairType.x25519,
      ),
    );
    return _hkdf.deriveKey(
      secretKey: sharedSecret,
      nonce: ephemeralPublicKeyBytes,
      info: _kdfInfo,
    );
  }

  List<int> _buildAad({
    required List<int> ephemeralPublicKey,
    required List<int> senderPublicKey,
    required List<int> recipientPublicKey,
  }) =>
      [
        ...ephemeralPublicKey,
        ...senderPublicKey,
        ...recipientPublicKey,
      ];

  void _requireKeyLength(Uint8List key, String name) {
    if (key.length != _keyLength) {
      throw ArgumentError.value(key.length, name, 'Expected $_keyLength bytes');
    }
  }
}
