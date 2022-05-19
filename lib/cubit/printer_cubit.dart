import 'dart:convert';

import 'package:ui_peripheral_agent/cubit/peripheral_cubit.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';

class PrintNormalComplete extends PeripheralState {}

class PrintRetry extends PeripheralState {}

class PrintEvent extends PeripheralEvent {
  PrintEvent(this.event);

  final String event;

  @override
  List<Object> get props => [event];
}

class PrinterCubit extends PeripheralCubit {
  PrinterCubit(peripheralAgent, sessionId, peripheralId)
      : super(peripheralAgent, sessionId, peripheralId);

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
      // Protect against latent events after Bloc closed
      if (isClosed) {
        return;
      }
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
            } else if (response.status == 'STATUS') {
              emit(PrintEvent(response.data));
              emit(origState);
            }
            break;
        }
      }
    });
  }

  void printNormal(String message) {
    uiPeripheralAgent.printNormal(peripheralId, message);
  }

  void setPrintRetryState() {
    emit(PrintRetry());
  }

  @override
  void disablePeripheral() {
    if (state is PeripheralEnabled || state is PrintRetry) {
      uiPeripheralAgent.disablePeripheral(peripheralId);
    }
  }
}
