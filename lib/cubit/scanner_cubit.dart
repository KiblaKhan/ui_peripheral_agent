import 'dart:convert';

import 'package:ui_peripheral_agent/cubit/peripheral_cubit.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

class SoftScanEnabled extends PeripheralState {}

class SoftScanDisabled extends PeripheralState {}

class ScannerData extends PeripheralEvent {
  ScannerData(this.symbology, this.barcode);

  final String symbology;
  final String barcode;

  @override
  List<Object> get props => [symbology, barcode];
}

class ScannerCubit extends PeripheralCubit {
  ScannerCubit(peripheralAgent, peripheralId, sessionId)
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
          case 'SCANNER':
            if (response.status == 'STATUS') {
            } else if (response.status == 'DATA') {
              var data = response.data.split(',');
              emit(ScannerData(data[0], data[1]));
              emit(origState);
            } else if (response.status == 'SOFTENABLE') {
              emit(SoftScanEnabled());
              emit(origState);
            } else if (response.status == 'SOFTDISABLE') {
              emit(SoftScanDisabled());
              emit(origState);
            }
            break;
        }
      }
    });
  }

  void disableSoftScan() {
    UiPeripheralAgent.disableSoftScan(peripheralId);
  }

  void enableSoftScan() {
    UiPeripheralAgent.enableSoftScan(peripheralId);
  }
}
