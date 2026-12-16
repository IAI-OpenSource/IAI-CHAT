import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ble_radio_platform_interface.dart';

/// An implementation of [BleRadioPlatform] that uses method channels.
class MethodChannelBleRadio extends BleRadioPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('ble_radio');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
