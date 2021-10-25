
import 'dart:async';

import 'package:flutter/services.dart';

class UiPeripheralAgent {
  static const MethodChannel _channel = MethodChannel('ui_peripheral_agent');

  static Future<String?> get platformVersion async {
    final String? version = await _channel.invokeMethod('getPlatformVersion');
    return version;
  }
}
