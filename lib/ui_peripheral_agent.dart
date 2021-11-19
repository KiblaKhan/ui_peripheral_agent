import 'dart:async';
import 'dart:developer';

import 'package:flutter/services.dart';

class UiPeripheralAgent {
  static final _uiPeripheralAgent = UiPeripheralAgent._internal();
  factory UiPeripheralAgent() {
    return _uiPeripheralAgent;
  }
  UiPeripheralAgent._internal() {
    log('UIPeripheralAgent initialising');

    // Associate stream from native event channel
    _responseStream = _eventChannel.receiveBroadcastStream();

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
  static const _methodChannel = MethodChannel('ui_peripheral_agent');
  static const _eventChannel = EventChannel('ui_peripheral_agent/event');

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

  // Errors when handling native layer events
  void _onError(Object error) {
    // TODO: Handle errors and pass back to client
    log('Error communicating with native layer: ${error.toString()}');
  }

  static Future<void> openSession(
    String sessionId,
    List<String> peripheralList,
  ) async {
    await _methodChannel.invokeMethod('openSession', {
      'sessionId': sessionId,
      'peripheralList': peripheralList,
    });
  }

  static Future<void> printNormal(String peripheral, String message) async {
    await _methodChannel.invokeMethod('printNormal', {
      'peripheral': peripheral,
      'text': message,
    });
  }

  static Future<void> openPeripheral(String peripheral) async {
    log('ANDY: requesting openPeripheral with peripheralId $peripheral');
    await _methodChannel.invokeMethod('openPeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> closePeripheral(String peripheral) async {
    await _methodChannel.invokeMethod('closePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> claimPeripheral(String peripheral) async {
    await _methodChannel.invokeMethod('claimPeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> releasePeripheral(String peripheral) async {
    await _methodChannel.invokeMethod('releasePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> enablePeripheral(String peripheral) async {
    await _methodChannel.invokeMethod('enablePeripheral', {
      'peripheral': peripheral,
    });
  }

  static Future<void> disablePeripheral(String peripheral) async {
    await _methodChannel.invokeMethod('disablePeripheral', {
      'peripheral': peripheral,
    });
  }

  // Close down all resources
  void dispose() {
    // TODO: Close down
  }
}
