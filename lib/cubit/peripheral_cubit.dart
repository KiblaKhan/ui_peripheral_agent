import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

part 'peripheral_state.dart';

class PeripheralCubit extends Cubit<PeripheralState> {
  PeripheralCubit(
    this.uiPeripheralAgent,
    this.peripheralId,
    this.sessionId,
  ) : super(PeripheralInitial());

  final String peripheralId;
  final String sessionId;
  final UiPeripheralAgent uiPeripheralAgent;

  bool _listening = false;

  PeripheralState _previousState = PeripheralInitial();
  PeripheralState get previousState => _previousState;

  Future<void> listenForEvents() async {
    if (_listening) {
      return;
    } else {
      _listening = true;
    }

    // Listen to Peripheral Agent response stream
    uiPeripheralAgent.responseStream.listen((event) {
      Map<String, dynamic> map;
      map = jsonDecode(event.toString());
      var response = PeripheralAgentResponse.fromJson(map);
      if (response.peripheralId == peripheralId) {
        _previousState = state;
        switch (response.type) {
          case 'SESSION':
            if (response.status == 'OPENED') {
              emit(SessionOpened());
            } else if (response.status == 'CLOSED') {
              emit(SessionClosed());
            }
            break;
          case 'PERIPHERAL':
            if (response.status == 'OPENED') {
              emit(PeripheralOpened());
            } else if (response.status == 'CLOSED') {
              emit(PeripheralInitial());
            } else if (response.status == 'CLAIMED') {
              emit(PeripheralClaimed());
            } else if (response.status == 'RELEASED') {
              emit(PeripheralOpened());
            } else if (response.status == 'ENABLED') {
              emit(PeripheralEnabled());
            } else if (response.status == 'DISABLED') {
              emit(PeripheralClaimed());
            }
            break;
          case 'PRINTER':
            break;
          case 'SCANNER':
            if (response.status == 'STATUS') {
            } else if (response.status == 'DATA') {
              var data = response.data.split(',');
              emit(ScannerData(data[1], data[0]));
              emit(_previousState);
            }
            break;
        }
      }
    });
  }

  void openPeripheral() {
    if (state is PeripheralInitial || state is PeripheralClosed) {
      UiPeripheralAgent.openPeripheral(peripheralId);
    }
  }

  void claimPeripheral() {
    if (state is PeripheralOpened) {
      UiPeripheralAgent.claimPeripheral(peripheralId);
    }
  }

  void enablePeripheral() {
    if (state is PeripheralClaimed || state is PeripheralDisabled) {
      UiPeripheralAgent.enablePeripheral(peripheralId);
    }
  }

  void disablePeripheral() {
    if (state is PeripheralEnabled) {
      UiPeripheralAgent.disablePeripheral(peripheralId);
    }
  }

  void releasePeripheral() {
    if (state is PeripheralClaimed) {
      UiPeripheralAgent.releasePeripheral(peripheralId);
    }
  }

  void closePeripheral() {
    UiPeripheralAgent.closePeripheral(peripheralId);
  }
}
