import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubit.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

class ScanningPage extends StatefulWidget {
  const ScanningPage({Key? key}) : super(key: key);

  @override
  State<ScanningPage> createState() => _ScanningPageState();
}

class _ScanningPageState extends State<ScanningPage> {
  var _scannedItemList = [];

  var _scannerEnabled = false;

  @override
  void initState() {
    super.initState();

    // Request Peripheral Agent to open configured scanner
    openScanner();
  }

  void closeScanner() async {
    await UiPeripheralAgent.closeScanner;
  }

  void enableScanner() async {
    await UiPeripheralAgent.enableScanner;
  }

  void disableScanner() async {
    await UiPeripheralAgent.disableScanner;
  }

  void openScanner() async {
    await UiPeripheralAgent.openScanner;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: UiuxColours.appBarColour,
          centerTitle: true,
          title: const Text(
            "Scanning Page",
          ),
        ),
        body: SafeArea(
          child: Column(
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
                    buttonWidth: 100.0,
                    child: const Text('Enable'),
                    buttonDisabled: _scannerEnabled,
                    onPressed: () {
                      setState(() {
                        enableScanner();
                        _scannerEnabled = true;
                      });
                    },
                  ),
                  const SizedBox(width: 30),
                  GeneralButton(
                    style: ECPButtonStyles.primaryButtonStyle,
                    buttonHeight: 40.0,
                    buttonWidth: 100.0,
                    child: const Text('Disable'),
                    buttonDisabled: !_scannerEnabled,
                    onPressed: () {
                      setState(() {
                        disableScanner();
                        _scannerEnabled = false;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              BlocConsumer<PeripheralAgentCubit, PeripheralAgentState>(
                listener: (context, state) {
                  if (state is PeripheralAgentScannerResult) {
                    var _detail =
                        'Symbology: ${state.symbology} Barcode: ${state.barcode}';
                    _scannedItemList.add(_detail);
                  }
                },
                builder: (context, state) {
                  return SizedBox(
                    height: 340.0,
                    child: _showScrollableList(),
                  );
                },
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GeneralButton(
                      onPressed: () {
                        closeScanner();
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
          ),
        ),
      ),
    );
  }

  Scrollbar _showScrollableList() {
    return Scrollbar(
      thickness: 10,
      isAlwaysShown: true,
      child: ListView.builder(
        //reverse: true,
        scrollDirection: Axis.vertical,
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
