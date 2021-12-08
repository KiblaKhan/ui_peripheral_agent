import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';
import 'package:ui_peripheral_agent_example/app/app_config.dart';

import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class ScanningPage extends StatefulWidget {
  const ScanningPage({Key? key}) : super(key: key);

  @override
  State<ScanningPage> createState() => _ScanningPageState();
}

class _ScanningPageState extends State<ScanningPage> {
  var _scannedItemList = [];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ScannerCubit>(context).listenForEvents();
  }

  void openPeripheral(String peripheral) async {
    await UiPeripheralAgent.openPeripheral(peripheral);
  }

  void closePeripheral(String peripheral) async {
    await UiPeripheralAgent.closePeripheral(peripheral);
  }

  void claimPeripheral(String peripheral) async {
    await UiPeripheralAgent.claimPeripheral(peripheral);
  }

  void releasePeripheral(String peripheral) async {
    await UiPeripheralAgent.releasePeripheral(peripheral);
  }

  void enablePeripheral(peripheral) async {
    await UiPeripheralAgent.enablePeripheral(peripheral);
  }

  void disablePeripheral(String peripheral) async {
    await UiPeripheralAgent.disablePeripheral(peripheral);
  }

  Future<void> disposePeripheral(String peripheral) async {
    await UiPeripheralAgent.disablePeripheral(peripheral);
    await UiPeripheralAgent.releasePeripheral(peripheral);
    await UiPeripheralAgent.closePeripheral(peripheral);
  }

  @override
  Widget build(BuildContext context) {
    var peripheralCubit = BlocProvider.of<ScannerCubit>(context);
    peripheralCubit.openPeripheral();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: UiuxColours.appBarColour,
        centerTitle: true,
        title: const Text(
          'Scanning Page',
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<ScannerCubit, PeripheralState>(
          listener: (context, state) {
            if (state is ScannerData) {
              var _detail =
                  'Symbology: ${state.symbology} Barcode: ${state.barcode}';
              _scannedItemList.add(_detail);

              SchedulerBinding.instance!.addPostFrameCallback((_) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                );
              });
            }
          },
          listenWhen: (previousState, nextState) {
            return nextState is ScannerData;
          },
          builder: (context, state) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      buttonDisabled:
                          peripheralCubit.state is! PeripheralOpened,
                      onPressed: () {
                        setState(() {
                          claimPeripheral(peripheralCubit.peripheralId);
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
                      buttonDisabled:
                          peripheralCubit.state is! PeripheralClaimed,
                      onPressed: () {
                        setState(() {
                          enablePeripheral(peripheralCubit.peripheralId);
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
                      buttonDisabled:
                          peripheralCubit.state is! PeripheralEnabled,
                      onPressed: () {
                        setState(() {
                          disablePeripheral(peripheralCubit.peripheralId);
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
                      buttonDisabled:
                          peripheralCubit.state is! PeripheralClaimed,
                      onPressed: () {
                        setState(() {
                          releasePeripheral(peripheralCubit.peripheralId);
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(height: 340.0, child: _showScrollableList()),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GeneralButton(
                        onPressed: () async {
                          var appConfig = AppConfig.of(context);
                          UiPeripheralAgent.openSession(
                            appConfig.peripheralSessionId,
                            [
                              appConfig.printerIdentifier,
                              appConfig.scannerIdentifier,
                            ],
                          );
                        },
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 100.0,
                        child: const Text('OpenS'),
                      ),
                      const SizedBox(width: 10.0),
                      GeneralButton(
                        onPressed: () async {
                          peripheralCubit.openPeripheral();
                        },
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 100.0,
                        child: const Text('OpenP'),
                      ),
                      const SizedBox(width: 10.0),
                      GeneralButton(
                        onPressed: () async {
                          await disposePeripheral(peripheralCubit.peripheralId);
                          _scannedItemList = [];
                          Navigator.pushNamedAndRemoveUntil(context,
                              AppRouting.home, (Route<dynamic> route) => false);
                        },
                        style: ECPButtonStyles.primaryButtonStyle,
                        buttonHeight: 40.0,
                        buttonWidth: 100.0,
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
        itemCount: _scannedItemList.length,
        itemBuilder: (BuildContext context, int index) => Card(
          child: SizedBox(
            width: 160.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(_scannedItemList[index]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
