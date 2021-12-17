import 'dart:convert';

import 'package:ui_peripheral_agent/cubit/peripheral_cubit.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

class PrintNormalComplete extends PeripheralState {}

class PrinterCubit extends PeripheralCubit {
  PrinterCubit(peripheralAgent, peripheralId, sessionId)
      : super(peripheralAgent, peripheralId, sessionId);

  bool _listening = false;

  @override
  Future<void> listenForEvents() async {
    // Listen for peripheral responses/events
    super.listenForEvents();

    if (_listening) {
      return;
    } else {
      _listening = true;
    }

    // Listen for printer specific responses/events
    uiPeripheralAgent.responseStream.listen((event) {
      Map<String, dynamic> map;
      map = jsonDecode(event.toString());
      var response = PeripheralAgentResponse.fromJson(map);
      if (response.peripheralId == peripheralId) {
        var origState = state;
        switch (response.responseType) {
          case 'PRINTER':
            if (response.status == 'COMPLETE') {
              emit(PrintNormalComplete());
              emit(origState);
            }
            break;
        }
      }
    });
  }

  void printNormal(String message) {
    UiPeripheralAgent.printNormal(peripheralId, message);
  }
}
