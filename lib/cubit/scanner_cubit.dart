import 'dart:convert';

import 'package:ui_peripheral_agent/cubit/peripheral_cubit.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';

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
  ScannerCubit(peripheralAgent, sessionId, peripheralId)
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
    uiPeripheralAgent.disableSoftScan(peripheralId);
  }

  void enableSoftScan() {
    uiPeripheralAgent.enableSoftScan(peripheralId);
  }
}
