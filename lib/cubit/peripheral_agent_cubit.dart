import 'dart:convert';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

part 'peripheral_agent_state.dart';

class PeripheralAgentCubit extends Cubit<PeripheralAgentState> {
  final UiPeripheralAgent _uiPeripheralAgent;

  var _initialised = false;

  PeripheralAgentCubit(this._uiPeripheralAgent)
      : super(PeripheralAgentInitial());

  /// Listen to events coming from the Peripheral Agent and pass back to UI
  void listenForEvents() async {
    if (_initialised) {
      return;
    } else {
      _initialised = true;
    }

    // Listen to Peripheral Agent response stream
    _uiPeripheralAgent.responseStream.listen(
      (event) {
        log('UIPA: Received event from Peripheral Agent - ${event.toString()}');
        Map<String, dynamic> _map;
        _map = jsonDecode(event.toString());
        var _response = PeripheralAgentResponse.fromJson(_map);
        switch (_response.type) {
          case 'SCANNER':
            if (_response.status == 'ENABLED') {
              emit(PeripheralAgentScannerOnline());
            }
            if (_response.status == 'DISABLED') {
              emit(PeripheralAgentScannerOffline());
            }
            if (_response.status == 'DATA') {
              var _data = _response.data.split(',');
              // Emit result back to UI for building
              emit(PeripheralAgentScannerResult(_data[1], _data[0]));
              // Make sure to return to online state
              emit(PeripheralAgentScannerOnline());
            }
            break;
        }
      },
    );
  }
}
