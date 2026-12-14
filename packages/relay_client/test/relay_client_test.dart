import 'dart:convert';
import 'dart:io';

import 'package:relay_client/relay_client.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer server;
  late RelayClient client;
  final received = <Map<String, dynamic>>[];

  setUp(() async {
    received.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      if (request.uri.path == '/v1/flux') {
        final socket = await WebSocketTransformer.upgrade(request);
        socket.listen((event) {
          final body = jsonDecode(event as String) as Map<String, Object?>;
          if (body['peer_id'] == 'inconnu') {
            socket.close();
            return;
          }
          socket.add(jsonEncode({'octets': base64Encode(utf8.encode('pong'))}));
        });
        return;
      }

      if (request.uri.path == '/v1/boite/absent' && request.method == 'POST') {
        request.response.statusCode = 404;
        request.response.write('destinataire inconnu');
        await request.response.close();
        return;
      }

      final body = request.method == 'GET'
          ? <String, dynamic>{}
          : (jsonDecode(await utf8.decoder.bind(request).join()) as Map)
                .cast<String, dynamic>();
      received.add({'method': request.method, 'path': request.uri.path, ...body});

      request.response.statusCode = request.method == 'POST' ? 202 : 200;
      if (request.method == 'GET') {
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({
            'messages': [
              {
                'octets': base64Encode([1, 2, 3]),
                'expire_le': '2026-12-18T18:00:00.000Z',
              },
            ],
          }),
        );
      }
      await request.response.close();
    });
    client = RelayClient(
      baseUri: Uri.parse('http://${server.address.host}:${server.port}'),
    );
  });

  tearDown(() async {
    client.close();
    await server.close(force: true);
  });

  test('register and deposit send opaque bytes', () async {
    await client.register(
      publicKey: [9, 9],
      proof: [1],
      notificationToken: 'jeton',
    );
    await client.deposit(
      peerId: 'aabbccdd',
      bytes: [7, 8],
      expiresAt: DateTime.utc(2026, 12, 18, 18),
    );

    expect(received[0]['path'], '/v1/identites');
    expect(received[0]['cle_publique'], base64Encode([9, 9]));
    expect(received[0]['preuve'], base64Encode([1]));
    expect(received[0]['jeton_notification'], 'jeton');
    expect(received[1]['path'], '/v1/boite/aabbccdd');
    expect(received[1]['octets'], base64Encode([7, 8]));
    expect(received[1]['expire_le'], '2026-12-18T18:00:00.000Z');
  });

  test('take returns the bytes and forgets the clear text', () async {
    final pending = await client.take('aabbccdd');

    expect(pending.single.bytes, [1, 2, 3]);
    expect(pending.single.expiresAt, DateTime.utc(2026, 12, 18, 18));
  });

  test('an unknown recipient is a failure', () async {
    expect(
      client.deposit(
        peerId: 'absent',
        bytes: [1],
        expiresAt: DateTime.utc(2026, 12, 18),
      ),
      throwsA(
        isA<RelayException>().having((error) => error.statusCode, 'status', 404),
      ),
    );
  });

  test('listen sends the peer id and yields pushed bytes', () async {
    final bytes = await client.listen('aabbccdd').first;

    expect(bytes, utf8.encode('pong'));
  });
}
