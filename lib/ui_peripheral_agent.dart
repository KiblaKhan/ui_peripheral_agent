import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ui_peripheral_agent/model/eft_pay_request.dart';
import 'package:ui_peripheral_agent/model/eft_refund_request.dart';
import 'package:ui_peripheral_agent/model/eft_void_request.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent_exception.dart';

class UiPeripheralAgent {
  static const String generalPeripheral = '_pa_general_';

  void initialise() {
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
  final methodChannel = const MethodChannel('ui_peripheral_agent');

  @visibleForTesting
  final eventChannel = const EventChannel('ui_peripheral_agent/event');

  // Controller for PeripheralEvents from native layer
  final _eventController = StreamController<String>();

  // Stream of PeripheralEvents from native layer
  late Stream<dynamic> _responseStream;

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

  Future<void> getPeripherals() async {
    await methodChannel.invokeMethod('getPeripherals');
  }

  Future<void> openSession(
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

  Future<void> closeSession(String sessionId) async {
    if (sessionId.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod(
      'closeSession',
      {'sessionId': sessionId},
    );
  }

  Future<void> printNormal(String peripheral, String message) async {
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

  Future<void> payRequest(
      String peripheral, EFTPayRequest payRequestData) async {
    await methodChannel.invokeMethod('payRequest', {
      'peripheral': peripheral,
      'payRequestData': payRequestData.toJson(),
    });
  }

  Future<void> voidRequest(
      String peripheral, EFTVoidRequest voidRequestData) async {
    await methodChannel.invokeMethod('voidRequest', {
      'peripheral': peripheral,
      'voidRequestData': voidRequestData.toJson(),
    });
  }

  Future<void> refundRequest(
      String peripheral, EFTRefundRequest refundRequestData) async {
    await methodChannel.invokeMethod('refundRequest', {
      'peripheral': peripheral,
      'refundRequestData': refundRequestData.toJson(),
    });
  }

  Future<void> disableSoftScan(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('disableSoftScan', {
      'peripheral': peripheral,
    });
  }

  Future<void> enableSoftScan(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('enableSoftScan', {
      'peripheral': peripheral,
    });
  }

  Future<void> openPeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('openPeripheral', {
      'peripheral': peripheral,
    });
  }

  Future<void> closePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('closePeripheral', {
      'peripheral': peripheral,
    });
  }

  Future<void> claimPeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('claimPeripheral', {
      'peripheral': peripheral,
    });
  }

  Future<void> releasePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('releasePeripheral', {
      'peripheral': peripheral,
    });
  }

  Future<void> enablePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('enablePeripheral', {
      'peripheral': peripheral,
    });
  }

  Future<void> disablePeripheral(String peripheral) async {
    if (peripheral.isEmpty) {
      throw UiPeripheralAgentMissingParameter();
    }
    await methodChannel.invokeMethod('disablePeripheral', {
      'peripheral': peripheral,
    });
  }

  Future<void> directIO(
      String peripheral, String command, Map<String, String> params) async {
    await methodChannel.invokeMethod('directIO', {
      'peripheral': peripheral,
      'directIOCommand': command,
      'directIOParams': params,
    });
  }

  // Close down all resources
  void dispose(String peripheral) {
    disablePeripheral(peripheral);
    releasePeripheral(peripheral);
    closePeripheral(peripheral);

    // TODO: Close down connection to native layer
  }
}
