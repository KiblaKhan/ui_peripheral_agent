import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent_example/app/app_config.dart';

import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/app/app_peripherals.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  void initialisePA(BuildContext context) async {
    // Inform Cubits to start listening for Peripheral Agent events
    await BlocProvider.of<PrinterCubit>(context).listenForEvents();
    await BlocProvider.of<ScannerCubit>(context).listenForEvents();

    // Open a new session with the required peripherals
    var appConfig = AppConfig.of(context);
    await UiPeripheralAgent.openSession(
      appConfig.peripheralSessionId,
      [
        appConfig.printerIdentifier,
        appConfig.scannerIdentifier,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    initialisePA(context);
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // const Text('Peripheral Agent Status:' 'Offline'),
              const SizedBox(
                height: 20,
              ),
              GeneralButton(
                onPressed: () {
                  Navigator.popAndPushNamed(
                    context,
                    AppRouting.scanning,
                  );
                },
                style: ECPButtonStyles.primaryButtonStyle,
                buttonHeight: 40,
                buttonWidth: 200,
                child: const Text('Scan'),
              ),
              const SizedBox(
                height: 20,
              ),
              GeneralButton(
                onPressed: () {
                  Navigator.popAndPushNamed(
                    context,
                    AppRouting.printing,
                  );
                },
                style: ECPButtonStyles.primaryButtonStyle,
                buttonHeight: 40,
                buttonWidth: 200,
                child: const Text('Print'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
