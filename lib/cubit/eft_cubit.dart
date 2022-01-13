import 'dart:convert';

import 'package:ui_peripheral_agent/cubit/peripheral_cubit.dart';
import 'package:ui_peripheral_agent/model/authorization_detail.dart';
import 'package:ui_peripheral_agent/model/eft_pay_request.dart';
import 'package:ui_peripheral_agent/model/eft_refund_request.dart';
import 'package:ui_peripheral_agent/model/eft_void_request.dart';
import 'package:ui_peripheral_agent/model/peripheral_agent_response.dart';

class PaymentCompleted extends PeripheralEvent {
  PaymentCompleted(this.authorizationDetail);

  final AuthorizationDetail authorizationDetail;

  @override
  List<Object> get props => [authorizationDetail];
}

class PaymentVoided extends PeripheralEvent {
  PaymentVoided(this.authorizationDetail);

  final AuthorizationDetail authorizationDetail;

  @override
  List<Object> get props => [authorizationDetail];
}

class PaymentRefunded extends PeripheralEvent {
  PaymentRefunded(this.authorizationDetail);

  final AuthorizationDetail authorizationDetail;

  @override
  List<Object> get props => [authorizationDetail];
}

class EFTCubit extends PeripheralCubit {
  EFTCubit(peripheralAgent, peripheralId, sessionId)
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
          case 'EFT':
            if (response.status == 'PAY_COMPLETE') {
              var authDetail =
                  AuthorizationDetail.fromJson(json.decode(response.data));
              emit(PaymentCompleted(authDetail));
              emit(origState);
            } else if (response.status == 'VOID_COMPLETE') {
              var authDetail =
                  AuthorizationDetail.fromJson(json.decode(response.data));
              emit(PaymentVoided(authDetail));
              emit(origState);
            } else if (response.status == 'REFUND_COMPLETE') {
              var authDetail =
                  AuthorizationDetail.fromJson(json.decode(response.data));
              emit(PaymentRefunded(authDetail));
              emit(origState);
            }
            break;
        }
      }
    });
  }

  void payRequest(EFTPayRequest payRequestData) {
    uiPeripheralAgent.payRequest(peripheralId, payRequestData);
  }

  void voidRequest(EFTVoidRequest voidRequestData) {
    uiPeripheralAgent.voidRequest(peripheralId, voidRequestData);
  }

  void refundRequest(EFTRefundRequest refundRequestData) {
    uiPeripheralAgent.refundRequest(peripheralId, refundRequestData);
  }
}
