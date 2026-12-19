import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
//on expose juste startserver startClient send et received
class BleRadio {
  static const MethodChannel _methods = MethodChannel('org.iai.ble_radio/methods');
  static const EventChannel _events = EventChannel('org.iai.ble_radio/events');

  static Future<void> startServer() => _methods.invokeMethod<void>('startServer');
  static Future<void> startClient() => _methods.invokeMethod<void>('startClient');
  static Future<void> stop() => _methods.invokeMethod<void>('stop');

    static Future<void> send(Uint8List bytes) =>
      _methods.invokeMethod<void>('send', {'bytes': bytes});

  // stream bytes
  static Stream<Uint8List> get received =>
      _events.receiveBroadcastStream().map((e) => e as Uint8List);
}
