import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

void main() {
  const MethodChannel channel = MethodChannel('ui_peripheral_agent');

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    channel.setMockMethodCallHandler((MethodCall methodCall) async {
      return '42';
    });
  });

  tearDown(() {
    channel.setMockMethodCallHandler(null);
  });

  test('getPlatformVersion', () async {
    expect(await UiPeripheralAgent.platformVersion, '42');
  });
}
