import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';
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
  }

  void performSoftScan(ScannerCubit scannerCubit) async {
    Map<String, String> data = {'labelType': 'EAN13', 'data': '1234567890123'};
    scannerCubit.enableSoftScan();
    scannerCubit.directIO('simulateScanData', data);
    scannerCubit.disableSoftScan();
  }

  @override
  Widget build(BuildContext context) {
    var scannerCubit = BlocProvider.of<ScannerCubit>(context);
    scannerCubit.openPeripheral();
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
                      buttonDisabled: scannerCubit.state is! PeripheralOpened,
                      onPressed: () {
                        setState(() {
                          scannerCubit.claimPeripheral();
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
                      buttonDisabled: scannerCubit.state is! PeripheralClaimed,
                      onPressed: () {
                        setState(() {
                          scannerCubit.enablePeripheral();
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
                      buttonDisabled: scannerCubit.state is! PeripheralEnabled,
                      onPressed: () {
                        setState(() {
                          scannerCubit.disablePeripheral();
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
                      buttonDisabled: scannerCubit.state is! PeripheralClaimed,
                      onPressed: () {
                        setState(() {
                          scannerCubit.releasePeripheral();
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
                          scannerCubit.dispose();
                          _scannedItemList = [];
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
