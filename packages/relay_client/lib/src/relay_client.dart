import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

/// Octets en attente rendus par `GET /v1/boite/{peerId}`.
class PendingBytes {
  const PendingBytes({required this.bytes, required this.expiresAt});

  final List<int> bytes;
  final DateTime expiresAt;
}

class RelayException implements Exception {
  const RelayException(this.statusCode, this.detail);

  final int statusCode;
  final String detail;

  @override
  String toString() => 'RelayException($statusCode, $detail)';
}

/// Client des quatre routes. Le corps privé reste des octets opaques.
class RelayClient {
  RelayClient({required this.baseUri, http.Client? httpClient})
    : _http = httpClient ?? http.Client(),
      _ownsClient = httpClient == null;

  final Uri baseUri;
  final http.Client _http;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _http.close();
  }

  Future<void> register({
    required List<int> publicKey,
    required List<int> proof,
    required String notificationToken,
  }) {
    return _send(
      'POST',
      '/v1/identites',
      json: {
        'cle_publique': base64Encode(publicKey),
        'preuve': base64Encode(proof),
        'jeton_notification': notificationToken,
      },
    );
  }

  Future<void> deposit({
    required String peerId,
    required List<int> bytes,
    required DateTime expiresAt,
  }) {
    return _send(
      'POST',
      '/v1/boite/${Uri.encodeComponent(peerId)}',
      json: {
        'octets': base64Encode(bytes),
        'expire_le': expiresAt.toUtc().toIso8601String(),
      },
    );
  }

  Future<List<PendingBytes>> take(String peerId) async {
    final body = await _send(
      'GET',
      '/v1/boite/${Uri.encodeComponent(peerId)}',
    );
    final messages = body['messages'];
    if (messages is! List) {
      throw const RelayException(200, 'reponse sans messages');
    }
    return [
      for (final message in messages)
        PendingBytes(
          bytes: _decodeBytes(_asMap(message)['octets']),
          expiresAt: DateTime.parse(_asMap(message)['expire_le'] as String).toUtc(),
        ),
    ];
  }

  /// Ouvre `/v1/flux`, envoie `peer_id`, puis rend les octets poussés par le serveur.
  Stream<List<int>> listen(String peerId) {
    final channel = WebSocketChannel.connect(_fluxUri());
    channel.sink.add(jsonEncode({'peer_id': peerId}));
    return channel.stream.map((event) {
      final body = _asMap(jsonDecode(event as String));
      return _decodeBytes(body['octets']);
    });
  }

  Uri _fluxUri() {
    final scheme = switch (baseUri.scheme) {
      'https' => 'wss',
      'http' => 'ws',
      _ => baseUri.scheme,
    };
    return baseUri.replace(scheme: scheme, path: '/v1/flux');
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, Object?>? json,
  }) async {
    final uri = baseUri.replace(path: path);
    final response = await switch (method) {
      'POST' => _http.post(
        uri,
        headers: const {'content-type': 'application/json'},
        body: jsonEncode(json),
      ),
      'GET' => _http.get(uri),
      _ => throw ArgumentError.value(method, 'method'),
    };
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RelayException(response.statusCode, response.body);
    }
    if (response.body.isEmpty) return {};
    return _asMap(jsonDecode(response.body));
  }
}

Map<String, dynamic> _asMap(Object? decoded) {
  if (decoded is! Map) {
    throw const RelayException(0, 'reponse illisible');
  }
  return decoded.cast<String, dynamic>();
}

List<int> _decodeBytes(Object? value) {
  if (value is! String) {
    throw const RelayException(0, 'octets manquants');
  }
  return base64Decode(value);
}
