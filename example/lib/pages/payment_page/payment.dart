import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';
import 'package:ui_peripheral_agent/model/authorization_detail.dart';
import 'package:ui_peripheral_agent/model/card_entry_method.dart';
import 'package:ui_peripheral_agent/model/eft_pay_request.dart';
import 'package:ui_peripheral_agent/model/eft_refund_request.dart';
import 'package:ui_peripheral_agent/model/eft_void_request.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({Key? key}) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  var _paymentList = [];
  String fieldValue = "Nothing Entered";

  final ScrollController _scrollController = ScrollController();

  // Payment request
  String transactionNumber = "1234567890123";
  String merchantReference = "1234567890123";
  String amount = "1.00";
  var currencyCode = "EUR";
  var nodeId = "12345";
  var cashierLocale = "GBR";
  var customerLocale = "GBR";

  late AuthorizationDetail originalAuthorizationDetails;

  // Void or refund request
  var cardNumber = "1234567890123";
  var cardEntryMethod = CardEntryMethod.chip;
  var authorizationCode = "1234";
  var amountRequested = 1.00;
  var currencyCodeRequested = "EUR";
  var amountAuthorized = 1.00;
  var currencyCodeAuthorized = "EUR";
  var cardTypeUsed = "Mastercard";
  var trainingMode = false;
  var offline = false;
  Map<String, dynamic> attributes = {};

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var eftCubit = BlocProvider.of<EFTCubit>(context);
    eftCubit.openPeripheral();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: UiuxColours.appBarColour,
        centerTitle: true,
        title: const Text(
          'Payment Page',
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<EFTCubit, PeripheralState>(
          listener: (context, state) {
            var _detail = '';
            if (state is PaymentCompleted) {
              _detail =
                  'PaymentCompleted(Card: ${state.authorizationDetail
                  .cardNumber}, Transaction: ${state.authorizationDetail
                  .transactionNumber}, Requested: ${state.authorizationDetail
                  .amountRequested})';

              originalAuthorizationDetails = state.authorizationDetail;
            } else if (state is ErrorResponse) {
              _detail = 'ErrorResponse(${state.code}): ${state.message}';
            } else if (state is ErrorEvent) {
              _detail = 'ErrorEvent(${state.code}): ${state.message}';
            }

            if (_detail.isNotEmpty) {
              log(_detail);
              _paymentList.add(_detail);

              SchedulerBinding.instance!.addPostFrameCallback((_) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                );
              });
            }
          },
          builder: (context, state) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GeneralButton(
                      style: ECPButtonStyles.primaryButtonStyle,
                      buttonHeight: 40.0,
                      buttonWidth: 80.0,
                      child: const Text(
                        'Claim',
                        style: TextStyle(
                          fontSize: 12.0,
                        ),
                      ),
                      buttonDisabled: eftCubit.state is! PeripheralOpened,
                      onPressed: () {
                        setState(() {
                          eftCubit.claimPeripheral();
                        });
                      },
                    ),
                    const SizedBox(width: 5.0),
                    GeneralButton(
                      style: ECPButtonStyles.primaryButtonStyle,
                      buttonHeight: 40.0,
                      buttonWidth: 80.0,
                      child: const Text(
                        'Enable',
                        style: TextStyle(
                          fontSize: 12.0,
                        ),
                      ),
                      buttonDisabled: eftCubit.state is! PeripheralClaimed,
                      onPressed: () {
                        setState(() {
                          eftCubit.enablePeripheral();
                        });
                      },
                    ),
                    const SizedBox(width: 5.0),
                    GeneralButton(
                      style: ECPButtonStyles.primaryButtonStyle,
                      buttonHeight: 40.0,
                      buttonWidth: 80.0,
                      child: const Text(
                        'Disable',
                        style: TextStyle(
                          fontSize: 12.0,
                        ),
                      ),
                      buttonDisabled: eftCubit.state is! PeripheralEnabled,
                      onPressed: () {
                        setState(() {
                          eftCubit.disablePeripheral();
                        });
                      },
                    ),
                    const SizedBox(width: 5.0),
                    GeneralButton(
                      style: ECPButtonStyles.primaryButtonStyle,
                      buttonHeight: 40.0,
                      buttonWidth: 80.0,
                      child: const Text(
                        'Release',
                        style: TextStyle(
                          fontSize: 12.0,
                        ),
                      ),
                      buttonDisabled: eftCubit.state is! PeripheralClaimed,
                      onPressed: () {
                        setState(() {
                          eftCubit.releasePeripheral();
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),
                Card(
                  color: Colors.grey.shade100,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          enableInteractiveSelection: true,
                          onChanged: (text) {
                            transactionNumber = text;
                          },
                          maxLines: 1,
                          minLines: 1,
                          initialValue: transactionNumber,
                          keyboardType: TextInputType.text,
                          decoration: const InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            contentPadding: EdgeInsets.all(10),
                            border: OutlineInputBorder(),
                            label: Text("Transaction Number"),
                            hintText: "Transaction Number",
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          enableInteractiveSelection: true,
                          onChanged: (text) {
                            merchantReference = text;
                          },
                          maxLines: 1,
                          minLines: 1,
                          initialValue: merchantReference,
                          keyboardType: TextInputType.text,
                          decoration: const InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            contentPadding: EdgeInsets.all(10),
                            border: OutlineInputBorder(),
                            label: Text("Merchant Reference"),
                            hintText: "Merchant Reference",
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          enableInteractiveSelection: true,
                          onChanged: (text) {
                            amount = text;
                          },
                          maxLines: 1,
                          minLines: 1,
                          initialValue: amount,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            fillColor: Colors.white,
                            filled: true,
                            contentPadding: EdgeInsets.all(10),
                            border: OutlineInputBorder(),
                            label: Text("Amount"),
                            hintText: "Amount",
                          ),
                        ),
                      ),
                      // const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GeneralButton(
                            onPressed: () {
                              EFTPayRequest payRequestData = EFTPayRequest(
                                  nodeId: nodeId,
                                  cashierLocale: cashierLocale,
                                  customerLocale: customerLocale,
                                  transactionNumber: transactionNumber,
                                  merchantReference: merchantReference,
                                  amount: amount,
                                  currencyCode: currencyCode);
                              eftCubit.payRequest(payRequestData);
                            },
                            buttonDisabled:
                            eftCubit.state is! PeripheralEnabled,
                            style: ECPButtonStyles.primaryButtonStyle,
                            buttonHeight: 40.0,
                            buttonWidth: 100.0,
                            child: const Text('Pay'),
                          ),
                          const SizedBox(width: 5.0),
                          GeneralButton(
                            onPressed: () {
                              var voidAuthorizationDetails =
                              AuthorizationDetail(
                                  cardNumber: cardNumber,
                                  cardEntryMethod: cardEntryMethod,
                                  transactionNumber: transactionNumber,
                                  authorizationCode: authorizationCode,
                                  amountRequested: amountRequested,
                                  currencyCodeRequested:
                                  currencyCodeRequested,
                                  amountAuthorized: amountAuthorized,
                                  currencyCodeAuthorized:
                                  currencyCodeAuthorized,
                                  cardTypeUsed: cardTypeUsed,
                                  trainingMode: trainingMode,
                                  offline: offline,
                                  attributes: attributes);
                              EFTVoidRequest voidRequestData = EFTVoidRequest(
                                  originalAuthorizationDetails:
                                  voidAuthorizationDetails);
                              eftCubit.voidRequest(voidRequestData);
                            },
                            buttonDisabled:
                            eftCubit.state is! PeripheralEnabled,
                            style: ECPButtonStyles.primaryButtonStyle,
                            buttonHeight: 40.0,
                            buttonWidth: 100.0,
                            child: const Text('Void'),
                          ),
                          const SizedBox(width: 5.0),
                          GeneralButton(
                            onPressed: () {
                              var refundAuthorizationDetails = AuthorizationDetail(
                                  cardNumber: cardNumber,
                                  cardEntryMethod: cardEntryMethod,
                                  transactionNumber: transactionNumber,
                                  authorizationCode: authorizationCode,
                                  amountRequested: amountRequested,
                                  currencyCodeRequested: currencyCodeRequested,
                                  amountAuthorized: amountAuthorized,
                                  currencyCodeAuthorized: currencyCodeAuthorized,
                                  cardTypeUsed: cardTypeUsed,
                                  trainingMode: trainingMode,
                                  offline: offline,
                                  attributes: attributes);
                              EFTRefundRequest refundRequestData =
                              EFTRefundRequest(
                                  originalAuthorizationDetails:
                                  refundAuthorizationDetails);
                              eftCubit.refundRequest(refundRequestData);
                            },
                            buttonDisabled:
                            eftCubit.state is! PeripheralEnabled,
                            style: ECPButtonStyles.primaryButtonStyle,
                            buttonHeight: 40.0,
                            buttonWidth: 100.0,
                            child: const Text('Refund'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GeneralButton(
                            onPressed: () {
                              Map<String, String> data = {};
                              eftCubit.directIO('failNext', data);
                            },
                            buttonDisabled:
                            eftCubit.state is! PeripheralEnabled,
                            style: ECPButtonStyles.primaryButtonStyle,
                            buttonHeight: 40.0,
                            buttonWidth: 150.0,
                            child: const Text('ErrorResponse'),
                          ),
                          const SizedBox(width: 5.0),
                          GeneralButton(
                            onPressed: () {
                              Map<String, String> data = {};
                              eftCubit.directIO('failNextComplete', data);
                            },
                            buttonDisabled:
                            eftCubit.state is! PeripheralEnabled,
                            style: ECPButtonStyles.primaryButtonStyle,
                            buttonHeight: 40.0,
                            buttonWidth: 150.0,
                            child: const Text('ErrorEvent'),
                          ),
                        ]
                      ),
                      const SizedBox(height: 5.0),
                    ],
                  ),
                ),
                SizedBox(height: 140.0, child: _showScrollableList()),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GeneralButton(
                        onPressed: () async {
                          eftCubit.dispose();
                          _paymentList = [];
                          Navigator.pushNamedAndRemoveUntil(context,
                              AppRouting.home, (Route<dynamic> route) => false);
                        },
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 200.0,
                        child: const Text('Home'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            );
          },
        ),
      ),
    );
  }

  Scrollbar _showScrollableList() {
    return Scrollbar(
      thickness: 10,
      isAlwaysShown: true,
      controller: _scrollController,
      child: ListView.builder(
        //reverse: true,
        scrollDirection: Axis.vertical,
        controller: _scrollController,
        itemCount: _paymentList.length,
        itemBuilder: (BuildContext context, int index) =>
            Card(
              child: SizedBox(
                width: 160.0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(_paymentList[index]),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}
