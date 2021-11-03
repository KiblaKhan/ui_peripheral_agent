import 'dart:async';
import 'dart:developer';

import 'package:flutter/services.dart';

class UiPeripheralAgent {
  UiPeripheralAgent._internal() {
    log('UIPeripheralAgent initialising');
    // Note: Actual initialisation performed on Native layer as the service is
    // attached

    // Note: Currently no response from PA when being initialised so the
    // native layer won't deliver an event for this

    // Associate stream from native event channel
    _responseStream = _eventChannel.receiveBroadcastStream();

    // Listen for native events and handle them
    _responseStream.listen((event) {
      _onEvent(event);
    });
    _responseStream.handleError((error) {
      _onError(error);
    });

    // Stream to broadcast events to client
    responseStream = _eventController.stream.asBroadcastStream();
  }

  // UIPeripheralAgent is a singleton
  static final _uiPeripheralAgent = UiPeripheralAgent._internal();
  factory UiPeripheralAgent() {
    return _uiPeripheralAgent;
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

  // Printing Functionality
  static Future<String?> get closePrinter async {
    final String? result = await _methodChannel.invokeMethod('closePrinter');
    return result;
  }

  static Future<String?> get openPrinter async {
    final String? result = await _methodChannel.invokeMethod('openPrinter');
    return result;
  }

  static Future<void> sendToPrinter(String message) async {
    await _methodChannel.invokeMethod('sendToPrinter', {'text': message});
  }

  // Scanning Functionality
  static Future<String?> get closeScanner async {
    final String? result = await _methodChannel.invokeMethod('closeScanner');
    return result;
  }

  static Future<String?> get disableScanner async {
    final String? result = await _methodChannel.invokeMethod('disableScanner');
    return result;
  }

  static Future<String?> get enableScanner async {
    final String? result = await _methodChannel.invokeMethod('enableScanner');
    return result;
  }

  static Future<String?> get openScanner async {
    final String? result = await _methodChannel.invokeMethod('openScanner');
    return result;
  }

  // Close down all resources
  void dispose() {
    // TODO: Close down
  }
}
