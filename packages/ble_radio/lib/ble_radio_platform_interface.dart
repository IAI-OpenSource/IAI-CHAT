import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ble_radio_method_channel.dart';

abstract class BleRadioPlatform extends PlatformInterface {
  /// Constructs a BleRadioPlatform.
  BleRadioPlatform() : super(token: _token);

  static final Object _token = Object();

  static BleRadioPlatform _instance = MethodChannelBleRadio();

  /// The default instance of [BleRadioPlatform] to use.
  ///
  /// Defaults to [MethodChannelBleRadio].
  static BleRadioPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [BleRadioPlatform] when
  /// they register themselves.
  static set instance(BleRadioPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
