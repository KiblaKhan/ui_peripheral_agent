import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent_exception.dart';

void main() {
  // Log of method calls submitted
  final methodCallLog = <MethodCall>[];
  // Log of events received
  final eventLog = <String>[];

  UiPeripheralAgent uiPeripheralAgent = UiPeripheralAgent();

  TestWidgetsFlutterBinding.ensureInitialized();

  // Add new events to event log from stream subscription
  void _updateEventLog(msg) {
    eventLog.add(msg);
  }

  bool isEventMatched(
      String peripheralId, String responseType, String status, String data) {
    var ev = eventLog[0];
    if (ev.isEmpty) return false;
    var js = jsonDecode(eventLog[0]);
    if (js['peripheralId'].toString() != peripheralId) return false;
    if (js['responseType'].toString() != responseType) return false;
    if (js['status'].toString() != status) return false;
    if (js['data'].toString() != data) return false;
    return true;
  }

  // Immitating stream from native layer
  StreamSubscription eventSubscription = uiPeripheralAgent.eventChannel
      .receiveBroadcastStream()
      .listen(_updateEventLog);

  // Send a new event on the stream
  void raiseServiceEvent(String peripheralId, String responseType,
      String status, String data) async {
    var uiar = PeripheralAgentResponse(
        peripheralId: peripheralId,
        responseType: responseType,
        status: status,
        data: data);
    var json = jsonEncode(uiar);
    eventLog.add(json);
    await ServicesBinding.instance!.defaultBinaryMessenger
        .handlePlatformMessage(
      uiPeripheralAgent.eventChannel.name,
      uiPeripheralAgent.eventChannel.codec.encodeSuccessEnvelope(json),
      (_) {},
    );
  }

  group('$UiPeripheralAgent', () {
    setUp(() {
      uiPeripheralAgent.methodChannel
          .setMockMethodCallHandler((MethodCall methodCall) async {
        methodCallLog.add(methodCall);

        var peripheral = methodCall.arguments['peripheral'];

        switch (methodCall.method) {
          case 'openSession':
            raiseServiceEvent('', 'SESSION', 'OPEN', '');
            break;
          case 'printNormal':
            break;
          case 'enablePeripheral':
            raiseServiceEvent(peripheral, 'PERIPHERAL', 'ENABLED', '');
            break;
          case 'disablePeripheral':
            raiseServiceEvent(peripheral, 'PERIPHERAL', 'DISABLED', '');
            break;
          case 'openPeripheral':
            raiseServiceEvent(peripheral, 'PERIPHERAL', 'OPENED', '');
            break;
          case 'closePeripheral':
            raiseServiceEvent(peripheral, 'PERIPHERAL', 'CLOSED', '');
            break;
          case 'claimPeripheral':
            raiseServiceEvent(peripheral, 'PERIPHERAL', 'CLAIMED', '');
            break;
          case 'releasePeripheral':
            raiseServiceEvent(peripheral, 'PERIPHERAL', 'RELEASED', '');
            break;
          default:
            return null;
        }
      });
      methodCallLog.clear();
      eventLog.clear();
      uiPeripheralAgent.initialise();
    });

    tearDown(() {
      eventSubscription.cancel();
    });

    group('Session Handling:', () {
      test('openSession, missing sessionId', () async {
        expect(() => uiPeripheralAgent.openSession('', ['1', '2']),
            throwsA(isA<UiPeripheralAgentMissingParameter>()));
      });
      test('openSession, missing peripheralList', () async {
        expect(() => uiPeripheralAgent.openSession('1234', []),
            throwsA(isA<UiPeripheralAgentMissingParameter>()));
      });
      test('openSession, valid', () async {
        await (uiPeripheralAgent.openSession('1234', ['1', '2']));
        expect(methodCallLog, <Matcher>[
          isMethodCall('openSession', arguments: <String, dynamic>{
            'sessionId': '1234',
            'peripheralList': ['1', '2'],
          })
        ]);
        expect(isEventMatched('', 'SESSION', 'OPEN', ''), true);
      });
    });

    group('Printing: ', () {
      test('printNormal, missing peripheral', () async {
        expect(() => uiPeripheralAgent.printNormal('', 'helloworld'),
            throwsA(isA<UiPeripheralAgentMissingParameter>()));
      });

      test('printNormal', () async {
        await (uiPeripheralAgent.printNormal('printer1', 'helloworld'));
        expect(methodCallLog, <Matcher>[
          isMethodCall('printNormal', arguments: <String, dynamic>{
            'peripheral': 'printer1',
            'text': 'helloworld',
          })
        ]);
      });
    });

    group('Peripheral Enablement: ', () {
      test('enablePeripheral, missing peripheral', () async {
        expect(() => uiPeripheralAgent.enablePeripheral(''),
            throwsA(isA<UiPeripheralAgentMissingParameter>()));
      });
      test('enablePeripheral', () async {
        await (uiPeripheralAgent.enablePeripheral('someperipheral'));
        expect(methodCallLog, <Matcher>[
          isMethodCall('enablePeripheral', arguments: <String, dynamic>{
            'peripheral': 'someperipheral',
          })
        ]);
        expect(isEventMatched('someperipheral', 'PERIPHERAL', 'ENABLED', ''),
            true);
      });
      test('disablePeripheral, missing peripheral', () async {
        expect(() => uiPeripheralAgent.disablePeripheral(''),
            throwsA(isA<UiPeripheralAgentMissingParameter>()));
      });
      test('disablePeripheral', () async {
        await (uiPeripheralAgent.disablePeripheral('someperipheral'));
        expect(methodCallLog, <Matcher>[
          isMethodCall('disablePeripheral', arguments: <String, dynamic>{
            'peripheral': 'someperipheral',
          })
        ]);
        expect(isEventMatched('someperipheral', 'PERIPHERAL', 'DISABLED', ''),
            true);
      });
    });
    test('openPeripheral, missing peripheral', () async {
      expect(() => uiPeripheralAgent.openPeripheral(''),
          throwsA(isA<UiPeripheralAgentMissingParameter>()));
    });
    test('openPeripheral', () async {
      await (uiPeripheralAgent.openPeripheral('peripheral1234'));
      expect(methodCallLog, <Matcher>[
        isMethodCall('openPeripheral', arguments: <String, dynamic>{
          'peripheral': 'peripheral1234',
        })
      ]);
      expect(
          isEventMatched('peripheral1234', 'PERIPHERAL', 'OPENED', ''), true);
    });
    test('closePeripheral, missing peripheral', () async {
      expect(() => uiPeripheralAgent.closePeripheral(''),
          throwsA(isA<UiPeripheralAgentMissingParameter>()));
    });
    test('closePeripheral', () async {
      await (uiPeripheralAgent.closePeripheral('someperipheral'));
      expect(methodCallLog, <Matcher>[
        isMethodCall('closePeripheral', arguments: <String, dynamic>{
          'peripheral': 'someperipheral',
        })
      ]);
      expect(
          isEventMatched('someperipheral', 'PERIPHERAL', 'CLOSED', ''), true);
    });
    test('claimPeripheral, missing peripheral', () async {
      expect(() => uiPeripheralAgent.claimPeripheral(''),
          throwsA(isA<UiPeripheralAgentMissingParameter>()));
    });
    test('claimPeripheral', () async {
      await (uiPeripheralAgent.claimPeripheral('someperipheral'));
      expect(methodCallLog, <Matcher>[
        isMethodCall('claimPeripheral', arguments: <String, dynamic>{
          'peripheral': 'someperipheral',
        })
      ]);
      expect(
          isEventMatched('someperipheral', 'PERIPHERAL', 'CLAIMED', ''), true);
    });

    test('releasePeripheral, missing peripheral', () async {
      expect(() => uiPeripheralAgent.releasePeripheral(''),
          throwsA(isA<UiPeripheralAgentMissingParameter>()));
    });
    test('releasePeripheral', () async {
      await (uiPeripheralAgent.releasePeripheral('someperipheral'));
      expect(methodCallLog, <Matcher>[
        isMethodCall('releasePeripheral', arguments: <String, dynamic>{
          'peripheral': 'someperipheral',
        })
      ]);
      expect(
          isEventMatched('someperipheral', 'PERIPHERAL', 'RELEASED', ''), true);
    });
  });
}
