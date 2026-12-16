import 'package:flutter_test/flutter_test.dart';
import 'package:ble_radio/ble_radio.dart';
import 'package:ble_radio/ble_radio_platform_interface.dart';
import 'package:ble_radio/ble_radio_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockBleRadioPlatform
    with MockPlatformInterfaceMixin
    implements BleRadioPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final BleRadioPlatform initialPlatform = BleRadioPlatform.instance;

  test('$MethodChannelBleRadio is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelBleRadio>());
  });

  test('getPlatformVersion', () async {
    BleRadio bleRadioPlugin = BleRadio();
    MockBleRadioPlatform fakePlatform = MockBleRadioPlatform();
    BleRadioPlatform.instance = fakePlatform;

    expect(await bleRadioPlugin.getPlatformVersion(), '42');
  });
}
