import 'dart:async';
import 'dart:typed_data';

import 'package:ble_radio/ble_radio.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

// test L0 
// role = server ou client passé avec --dart-define=ROLE=server
// tout part dans les logs, on lit avec  adb logcat -s flutter
// les println du Kotlin sortent sous le tag System.out : adb logcat -s flutter System.out
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const role = String.fromEnvironment('ROLE', defaultValue: 'server');

  // ignore: avoid_print
  print('BLE_TEST start role=$role');

  await [
    Permission.bluetoothScan,
    Permission.bluetoothAdvertise,
    Permission.bluetoothConnect,
    Permission.locationWhenInUse,
  ].request();

  
  BleRadio.received.listen((bytes) {
    // ignore: avoid_print
    print('BLE_TEST recu ${bytes.length} octets: ${_hex(bytes)}');
  });

  if (role == 'server') {
    try {
      await BleRadio.startServer();
      // ignore: avoid_print
      print('BLE_TEST serveur demarre');
    } catch (e) {
      // ignore: avoid_print
      print('BLE_TEST startServer erreur: $e');
    }
  } else {
    try {
      await BleRadio.startClient();
      // ignore: avoid_print
      print('BLE_TEST client demarre, scan en cours');
      // ping toutes les 5s pour voir si ca passe 
      Timer.periodic(const Duration(seconds: 5), (_) {
        final ping = Uint8List.fromList('ping'.codeUnits);
        BleRadio.send(ping);
        // ignore: avoid_print
        print('BLE_TEST ping envoye');
      });
    } catch (e) {
      // ignore: avoid_print
      print('BLE_TEST startClient erreur: $e');
    }
  }

  // ecran vide hein on a pas besoin forcement d'ui pour L0
  runApp(const SizedBox.shrink());
}

String _hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
