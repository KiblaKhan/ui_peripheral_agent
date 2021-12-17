import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent_exception.dart';
//import 'package:ui_peripheral_agent/ui_peripheral_agent_exception.dart';

void main() {
  // Log of method calls submitted
  final methodCallLog = <MethodCall>[];
  // Log of events received
  final eventLog = <String>[];

  TestWidgetsFlutterBinding.ensureInitialized();

  // Add new events to event log from stream subscription
  void _updateEventLog(msg) {
    eventLog.add(msg);
  }

  // bool isEventMatched(
  //     String peripheralId, String type, String status, String data) {
  //   var ev = eventLog[0];
  //   if (ev.isEmpty) return false;
  //   var js = jsonDecode(eventLog[0]);
  //   if (js['peripheralId'].toString() != peripheralId) return false;
  //   if (js['type'].toString() != type) return false;
  //   if (js['status'].toString() != status) return false;
  //   if (js['data'].toString() != data) return false;
  //   return true;
  // }

  // Immitating stream from native layer
  StreamSubscription eventSubscription = UiPeripheralAgent.eventChannel
      .receiveBroadcastStream()
      .listen(_updateEventLog);

  // Send a new event on the stream
  void raiseServiceEvent(
      String peripheralId, String type, String status, String data) async {
    var uiar = PeripheralAgentResponse(
        peripheralId: peripheralId,
        responseType: type,
        status: status,
        data: data);
    var json = jsonEncode(uiar);
    eventLog.add(json);
    await ServicesBinding.instance!.defaultBinaryMessenger
        .handlePlatformMessage(
      UiPeripheralAgent.eventChannel.name,
      UiPeripheralAgent.eventChannel.codec.encodeSuccessEnvelope(json),
      (_) {},
    );
  }

  group('$UiPeripheralAgent', () {
    setUp(() {
      UiPeripheralAgent.methodChannel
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
    });

    tearDown(() {
      eventSubscription.cancel();
      UiPeripheralAgent().dispose();
    });

    //   group('Session Handling:', () {
    //     test('openSession, missing sessionId', () async {
    //       expect(() => UiPeripheralAgent.openSession('', ['1', '2']),
    //           throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //     });
    //     test('openSession, missing peripheralList', () async {
    //       expect(() => UiPeripheralAgent.openSession('1234', []),
    //           throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //     });
    //     test('openSession', () async {
    //       await (UiPeripheralAgent.openSession('1234', ['1', '2']));
    //       expect(methodCallLog, <Matcher>[
    //         isMethodCall('openSession', arguments: <String, dynamic>{
    //           'sessionId': '1234',
    //           'peripheralList': ['1', '2'],
    //         })
    //       ]);
    //       expect(isEventMatched('', 'SESSION', 'OPEN', ''), true);
    //     });
    //   });

    //   group('Printing: ', () {
    //     test('printNormal, missing peripheral', () async {
    //       expect(() => UiPeripheralAgent.printNormal('', 'helloworld'),
    //           throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //     });

    //     test('printNormal', () async {
    //       await (UiPeripheralAgent.printNormal('printer1', 'helloworld'));
    //       expect(methodCallLog, <Matcher>[
    //         isMethodCall('printNormal', arguments: <String, dynamic>{
    //           'peripheral': 'printer1',
    //           'text': 'helloworld',
    //         })
    //       ]);
    //     });
    //   });

    //   group('Peripheral Enablement: ', () {
    //     test('enablePeripheral, missing peripheral', () async {
    //       expect(() => UiPeripheralAgent.enablePeripheral(''),
    //           throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //     });
    //     test('enablePeripheral', () async {
    //       await (UiPeripheralAgent.enablePeripheral('someperipheral'));
    //       expect(methodCallLog, <Matcher>[
    //         isMethodCall('enablePeripheral', arguments: <String, dynamic>{
    //           'peripheral': 'someperipheral',
    //         })
    //       ]);
    //       expect(isEventMatched('someperipheral', 'PERIPHERAL', 'ENABLED', ''),
    //           true);
    //     });
    //     test('disablePeripheral, missing peripheral', () async {
    //       expect(() => UiPeripheralAgent.disablePeripheral(''),
    //           throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //     });
    //     test('disablePeripheral', () async {
    //       await (UiPeripheralAgent.disablePeripheral('someperipheral'));
    //       expect(methodCallLog, <Matcher>[
    //         isMethodCall('disablePeripheral', arguments: <String, dynamic>{
    //           'peripheral': 'someperipheral',
    //         })
    //       ]);
    //       expect(isEventMatched('someperipheral', 'PERIPHERAL', 'DISABLED', ''),
    //           true);
    //     });
    //   });
    //   test('openPeripheral, missing peripheral', () async {
    //     expect(() => UiPeripheralAgent.openPeripheral(''),
    //         throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //   });
    //   test('openPeripheral', () async {
    //     await (UiPeripheralAgent.openPeripheral('peripheral1234'));
    //     expect(methodCallLog, <Matcher>[
    //       isMethodCall('openPeripheral', arguments: <String, dynamic>{
    //         'peripheral': 'peripheral1234',
    //       })
    //     ]);
    //     expect(
    //         isEventMatched('peripheral1234', 'PERIPHERAL', 'OPENED', ''), true);
    //   });
    //   test('closePeripheral, missing peripheral', () async {
    //     expect(() => UiPeripheralAgent.closePeripheral(''),
    //         throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //   });
    //   test('closePeripheral', () async {
    //     await (UiPeripheralAgent.closePeripheral('someperipheral'));
    //     expect(methodCallLog, <Matcher>[
    //       isMethodCall('closePeripheral', arguments: <String, dynamic>{
    //         'peripheral': 'someperipheral',
    //       })
    //     ]);
    //     expect(
    //         isEventMatched('someperipheral', 'PERIPHERAL', 'CLOSED', ''), true);
    //   });
    //   test('claimPeripheral, missing peripheral', () async {
    //     expect(() => UiPeripheralAgent.claimPeripheral(''),
    //         throwsA(isA<UiPeripheralAgentMissingParameter>()));
    //   });
    //   test('claimPeripheral', () async {
    //     await (UiPeripheralAgent.claimPeripheral('someperipheral'));
    //     expect(methodCallLog, <Matcher>[
    //       isMethodCall('claimPeripheral', arguments: <String, dynamic>{
    //         'peripheral': 'someperipheral',
    //       })
    //     ]);
    //     expect(
    //         isEventMatched('someperipheral', 'PERIPHERAL', 'CLAIMED', ''), true);
    //   });

    test('releasePeripheral, missing peripheral', () async {
      expect(() => UiPeripheralAgent.releasePeripheral(''),
          throwsA(isA<UiPeripheralAgentMissingParameter>()));
    });
    // test('releasePeripheral', () async {
    //   await (UiPeripheralAgent.releasePeripheral('someperipheral'));
    //   expect(methodCallLog, <Matcher>[
    //     isMethodCall('releasePeripheral', arguments: <String, dynamic>{
    //       'peripheral': 'someperipheral',
    //     })
    //   ]);
    //   expect(
    //       isEventMatched('someperipheral', 'PERIPHERAL', 'RELEASED', ''), true);
    // });
  });
}
