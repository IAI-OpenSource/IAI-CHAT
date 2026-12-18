import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto_engine/crypto_engine.dart';
import 'package:cryptography/cryptography.dart';
import 'package:test/test.dart';

void main() {
  test('UnimplementedCryptoEngine exposes stable API', () {
    final engine = UnimplementedCryptoEngine();
    expect(engine, isA<CryptoEngine>());
  });

  test('generateIdentity creates 32-byte signing and exchange key pairs',
      () async {
    final engine = RealCryptoEngine();

    final idA = await engine.generateIdentity();
    final idB = await engine.generateIdentity();

    expect(idA.signingPublicKey, hasLength(32));
    expect(idA.signingPrivateKey, hasLength(32));
    expect(idA.exchangePublicKey, hasLength(32));
    expect(idA.exchangePrivateKey, hasLength(32));
    expect(idA.signingPublicKey, isNot(equals(idA.exchangePublicKey)));
    expect(idA.signingPublicKey, isNot(equals(idB.signingPublicKey)));
  });

  test('fingerprint is deterministic and differs across keys', () async {
    final engine = RealCryptoEngine();
    final idA = await engine.generateIdentity();
    final idB = await engine.generateIdentity();

    final fpA1 = engine.fingerprint(idA.signingPublicKey);
    final fpA2 = engine.fingerprint(idA.signingPublicKey);
    final fpB = engine.fingerprint(idB.signingPublicKey);

    expect(fpA1, matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(fpA1, equals(fpA2));
    expect(fpA1, isNot(equals(fpB)));
  });

  test('sign and verify succeed for valid signature', () async {
    final engine = RealCryptoEngine();
    final signer = await engine.generateIdentity();
    final data = Uint8List.fromList(utf8.encode('hello iai-chat'));

    final signature = await engine.sign(data: data, signer: signer);
    final valid = await engine.verify(
      data: data,
      signature: signature,
      publicKey: signer.signingPublicKey,
    );

    expect(signature, hasLength(64));
    expect(valid, isTrue);
  });

  test('verify returns false for tampered data, signature, key, or truncation',
      () async {
    final engine = RealCryptoEngine();
    final signer = await engine.generateIdentity();
    final other = await engine.generateIdentity();
    final data = Uint8List.fromList(utf8.encode('hello iai-chat'));
    final signature = await engine.sign(data: data, signer: signer);

    final tamperedData = Uint8List.fromList(data)..[0] ^= 0x01;
    final tamperedSig = Uint8List.fromList(signature)..[0] ^= 0x01;
    final truncatedSig = Uint8List.sublistView(signature, 0, 10);

    expect(
      await engine.verify(
        data: tamperedData,
        signature: signature,
        publicKey: signer.signingPublicKey,
      ),
      isFalse,
    );
    expect(
      await engine.verify(
        data: data,
        signature: tamperedSig,
        publicKey: signer.signingPublicKey,
      ),
      isFalse,
    );
    expect(
      await engine.verify(
        data: data,
        signature: signature,
        publicKey: other.signingPublicKey,
      ),
      isFalse,
    );
    expect(
      await engine.verify(
        data: data,
        signature: truncatedSig,
        publicKey: signer.signingPublicKey,
      ),
      isFalse,
    );
    expect(
      await engine.verify(
        data: data,
        signature: signature,
        publicKey: Uint8List(0),
      ),
      isFalse,
    );
  });

  test('encrypt and decrypt round-trip plaintext', () async {
    final engine = RealCryptoEngine();
    final alice = await engine.generateIdentity();
    final bob = await engine.generateIdentity();
    final plaintext = Uint8List.fromList(utf8.encode('secret mesh message'));

    final ciphertext = await engine.encrypt(
      plaintext: plaintext,
      recipientPublicKey: bob.exchangePublicKey,
      sender: alice,
    );
    final decrypted = await engine.decrypt(
      ciphertext: ciphertext,
      senderPublicKey: alice.exchangePublicKey,
      recipient: bob,
    );

    expect(ciphertext, isNot(equals(plaintext)));
    expect(decrypted, equals(plaintext));
  });

  test('encrypt uses ephemeral keys and supports empty plaintext', () async {
    final engine = RealCryptoEngine();
    final alice = await engine.generateIdentity();
    final bob = await engine.generateIdentity();
    final plaintext = Uint8List.fromList(utf8.encode('same message'));

    final c1 = await engine.encrypt(
      plaintext: plaintext,
      recipientPublicKey: bob.exchangePublicKey,
      sender: alice,
    );
    final c2 = await engine.encrypt(
      plaintext: plaintext,
      recipientPublicKey: bob.exchangePublicKey,
      sender: alice,
    );

    expect(c1, isNot(equals(c2)));

    final emptyCipher = await engine.encrypt(
      plaintext: Uint8List(0),
      recipientPublicKey: bob.exchangePublicKey,
      sender: alice,
    );
    final emptyPlain = await engine.decrypt(
      ciphertext: emptyCipher,
      senderPublicKey: alice.exchangePublicKey,
      recipient: bob,
    );
    expect(emptyPlain, isEmpty);
  });

  test('decrypt fails on tampering, wrong keys, or truncation', () async {
    final engine = RealCryptoEngine();
    final alice = await engine.generateIdentity();
    final bob = await engine.generateIdentity();
    final eve = await engine.generateIdentity();
    final plaintext = Uint8List.fromList(utf8.encode('confidential'));

    final ciphertext = await engine.encrypt(
      plaintext: plaintext,
      recipientPublicKey: bob.exchangePublicKey,
      sender: alice,
    );

    final tamperedBody = Uint8List.fromList(ciphertext)..[ciphertext.length - 1] ^= 0x01;
    final tamperedEph = Uint8List.fromList(ciphertext)..[0] ^= 0x01;

    await expectLater(
      engine.decrypt(
        ciphertext: tamperedBody,
        senderPublicKey: alice.exchangePublicKey,
        recipient: bob,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
    await expectLater(
      engine.decrypt(
        ciphertext: tamperedEph,
        senderPublicKey: alice.exchangePublicKey,
        recipient: bob,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
    await expectLater(
      engine.decrypt(
        ciphertext: ciphertext,
        senderPublicKey: alice.exchangePublicKey,
        recipient: eve,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
    await expectLater(
      engine.decrypt(
        ciphertext: ciphertext,
        senderPublicKey: eve.exchangePublicKey,
        recipient: bob,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
    await expectLater(
      engine.decrypt(
        ciphertext: Uint8List.sublistView(ciphertext, 0, 20),
        senderPublicKey: alice.exchangePublicKey,
        recipient: bob,
      ),
      throwsFormatException,
    );
    await expectLater(
      engine.encrypt(
        plaintext: plaintext,
        recipientPublicKey: Uint8List(4),
        sender: alice,
      ),
      throwsArgumentError,
    );

    final invalidIdentity = IdentityKeyPair(
      signingPublicKey: Uint8List(4),
      signingPrivateKey: Uint8List(4),
      exchangePublicKey: Uint8List(4),
      exchangePrivateKey: Uint8List(4),
    );
    await expectLater(
      engine.sign(data: plaintext, signer: invalidIdentity),
      throwsArgumentError,
    );
    await expectLater(
      engine.encrypt(
        plaintext: plaintext,
        recipientPublicKey: bob.exchangePublicKey,
        sender: invalidIdentity,
      ),
      throwsArgumentError,
    );
    await expectLater(
      engine.decrypt(
        ciphertext: ciphertext,
        senderPublicKey: alice.exchangePublicKey,
        recipient: invalidIdentity,
      ),
      throwsArgumentError,
    );
  });
}
