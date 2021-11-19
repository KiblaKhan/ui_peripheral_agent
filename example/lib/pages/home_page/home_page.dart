import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/app/app_peripherals.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Inform Cubits to start listening for Peripheral Agent events
    BlocProvider.of<PrinterCubit>(context).listenForEvents();
    BlocProvider.of<ScannerCubit>(context).listenForEvents();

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
