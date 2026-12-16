
import 'ble_radio_platform_interface.dart';

class BleRadio {
  Future<String?> getPlatformVersion() {
    return BleRadioPlatform.instance.getPlatformVersion();
  }
}
