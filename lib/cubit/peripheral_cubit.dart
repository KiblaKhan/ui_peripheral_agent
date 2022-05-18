import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

part 'peripheral_state.dart';

class PeripheralCubit extends Cubit<PeripheralState> {
  PeripheralCubit(this.uiPeripheralAgent, this.sessionId,
      [this.peripheralId = UiPeripheralAgent.generalPeripheral])
      : super(PeripheralInitial());

  final String sessionId;
  String peripheralId;
  final UiPeripheralAgent uiPeripheralAgent;

  bool _listening = false;

  bool _sessionActive = false;

  @mustCallSuper
  Future<void> listenForEvents() async {
    if (_listening) {
      return;
    } else {
      _listening = true;
    }

    // Listen to Peripheral Agent response stream
    uiPeripheralAgent.responseStream.listen((event) {
      // Protect against latent events after Bloc closed
      if (isClosed) {
        return;
      }
      Map<String, dynamic> map;
      map = jsonDecode(event.toString());
      var previousState = state;
      var response = PeripheralAgentResponse.fromJson(map);
      if (peripheralId == UiPeripheralAgent.generalPeripheral) {
        if (response.peripheralId == '_periphagent_') {
          if (response.responseType == 'QUERY') {
            emit(PeripheralsAvailable());
            emit(previousState);
          } else if (response.responseType == 'SESSION') {
            if (response.status == 'OPENED') {
              _sessionActive = true;
              emit(SessionOpened());
            } else if (response.status == 'CLOSED') {
              _sessionActive = false;
              emit(SessionClosed());
            }
          }
        }
      } else if (response.peripheralId == peripheralId) {
        switch (response.responseType) {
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
          case 'DIRECTIO':
            if (response.status == 'DATA') {
              emit(DirectIOResult(response.data));
              emit(previousState);
            }
            break;
          case 'ERROR_RESPONSE':
            emit(ErrorResponse(response.status, response.data));
            if (previousState is PeripheralOpened) {
              emit(PeripheralUnavailable());
            } else {
              emit(previousState);
            }
            break;
          case 'ERROR_EVENT':
            emit(ErrorEvent(response.status, response.data));
            emit(previousState);
            break;
        }
      }
    });
  }

  void updatePeripheralId(String newPeripheralId) {
    if (state is PeripheralInitial || state is PeripheralClosed) {
      peripheralId = newPeripheralId;
      emit(PeripheralIdUpdated());
      emit(state);
    }
  }

  void getPeripherals() {
    uiPeripheralAgent.getPeripherals();
  }

  void openSession(String sessionId, List<String> peripheralList) {
    if (_sessionActive == false) {
      uiPeripheralAgent.openSession(sessionId, peripheralList);
    }
  }

  void closeSession(String sessionId) {
    if (_sessionActive) {
      uiPeripheralAgent.closeSession(sessionId);
    }
  }

  void openPeripheral() {
    if (state is PeripheralInitial || state is PeripheralClosed) {
      uiPeripheralAgent.openPeripheral(peripheralId);
    }
  }

  void claimPeripheral() {
    if (state is PeripheralOpened) {
      uiPeripheralAgent.claimPeripheral(peripheralId);
    }
  }

  void enablePeripheral() {
    if (state is PeripheralClaimed || state is PeripheralDisabled) {
      uiPeripheralAgent.enablePeripheral(peripheralId);
    }
  }

  void disablePeripheral() {
    if (state is PeripheralEnabled) {
      uiPeripheralAgent.disablePeripheral(peripheralId);
    }
  }

  void releasePeripheral() {
    if (state is PeripheralClaimed) {
      uiPeripheralAgent.releasePeripheral(peripheralId);
    }
  }

  void closePeripheral() {
    uiPeripheralAgent.closePeripheral(peripheralId);
  }

  void directIO(String command, Map<String, String> params) {
    uiPeripheralAgent.directIO(peripheralId, command, params);
  }

  void dispose() {
    uiPeripheralAgent.dispose(peripheralId);
  }
}
