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
  final String peripheralId;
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
            }
            break;
        }
      }
    });
  }

  void getPeripherals() {
    UiPeripheralAgent.getPeripherals();
  }

  void openSession(String sessionId, List<String> peripheralList) {
    if (_sessionActive == false) {
      UiPeripheralAgent.openSession(sessionId, peripheralList);
    }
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
