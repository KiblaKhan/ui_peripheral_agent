import 'dart:async';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent_exception.dart';

class UiPeripheralAgent {
  static const String generalPeripheral = '_pa_general_';

  static final _uiPeripheralAgent = UiPeripheralAgent._internal();
  factory UiPeripheralAgent() {
    return _uiPeripheralAgent;
  }
  UiPeripheralAgent._internal() {
    log('UIPeripheralAgent initialising');

    // Associate stream from native event channel
    _responseStream = eventChannel.receiveBroadcastStream();

    // Listen for native events and handle them
    _responseStream.listen((event) {
      _onEvent(event);
    });

    _responseStream.handleError((error) {
      _onError(error);
    });

    // Stream to broadcast events back to the client
    responseStream = _eventController.stream.asBroadcastStream();
  }

  // Build comms channels between Dart and native layer
  @visibleForTesting
  static const methodChannel = MethodChannel('ui_peripheral_agent');

  @visibleForTesting
  static const eventChannel = EventChannel('ui_peripheral_agent/event');

  // Controller for PeripheralEvents from native layer
  static final _eventController = StreamController<String>();

  // Stream of PeripheralEvents from native layer
  static late Stream<dynamic> _responseStream;

  // Stream of PeripheralEvents broadcast to client
  late Stream<dynamic> responseStream;

  // Handle events received from native layer
  void _onEvent(dynamic event) {
    if (event == null) return;

    // Dispatch event to Flutter layer
    _eventController.sink.add(event);
  }

  void _onError(Object error) async {
    log('Error when communicating with native layer: ${error.toString()}');
    _eventController.sink.add(error.toString());
  }

  static Future<void> getPeripherals() async {
    await methodChannel.invokeMethod('getPeripherals');
  }

  static Future<void> openSession(
    String sessionId,
    List<String> peripheralList,
  ) async {
    if (sessionId.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    if (peripheralList.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('openSession', {
      'sessionId': sessionId,
      'peripheralList': peripheralList,
    });
  }

  static Future<void> printNormal(String peripheral, String message) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    if (message.isEmpty == false) {
      await methodChannel.invokeMethod('printNormal', {
        'peripheral': peripheral,
        'text': message,
      });
    }
  }

  static Future<void> disableSoftScan(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('disableSoftScan', {
      'peripheral': peripheral,
    });
  }

  static Future<void> enableSoftScan(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('enableSoftScan', {
      'peripheral': peripheral,
    });
  }

  static Future<void> openPeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('openPeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> closePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('closePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> claimPeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('claimPeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> releasePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('releasePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> enablePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('enablePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> disablePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('disablePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> directIO(
      String peripheral, String command, Map<String, String> params) async {
    await methodChannel.invokeMethod('directIO', {
      'peripheral': peripheral,
      'directIOCommand': command,
      'directIOParams': params,
    });
  }

  // Close down all resources
  void dispose() {
    // TODO: Close down
  }
}
