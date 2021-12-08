import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';

import 'package:ui_peripheral_agent_example/app/app_config.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  void initialisePA(BuildContext context) async {
    // Ensure listening for events
    BlocProvider.of<PeripheralCubit>(context).listenForEvents();

    // TODO: Hack for 2445
    UiPeripheralAgent.getPeripherals();
  }

  @override
  Widget build(BuildContext context) {
    initialisePA(context);

    return BlocConsumer<PeripheralCubit, PeripheralState>(
      listener: (context, state) {
        if (state is PeripheralsAvailable) {
          // TODO: Hack for 2445
          // Open session
          var appConfig = AppConfig.of(context);
          UiPeripheralAgent.openSession(
            appConfig.peripheralSessionId,
            [
              appConfig.printerIdentifier,
              appConfig.scannerIdentifier,
            ],
          );
        }
      },
      listenWhen: (previousState, nextState) {
        return (nextState is PeripheralsAvailable);
      },
      buildWhen: (previousState, nextState) {
        // Only rebuild when session state changes
        return (nextState is SessionOpened || nextState is SessionClosed);
      },
      builder: (context, state) {
        return SafeArea(
          child: Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  GeneralButton(
                    buttonDisabled: (state is! SessionOpened),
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
                    buttonDisabled: (state is! SessionOpened),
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
      },
    );
  }
}
