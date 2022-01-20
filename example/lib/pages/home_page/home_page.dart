import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/common_widgets/general_button.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PeripheralCubit, PeripheralState>(
      // buildWhen: (previousState, nextState) {
      //   // Only rebuild when session state changes
      //   return (nextState is SessionOpened || nextState is SessionClosed);
      // },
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
                  const SizedBox(
                    height: 20,
                  ),
                  GeneralButton(
                    buttonDisabled: (state is! SessionOpened),
                    onPressed: () {
                      Navigator.popAndPushNamed(
                        context,
                        AppRouting.payment,
                      );
                    },
                    style: ECPButtonStyles.primaryButtonStyle,
                    buttonHeight: 40,
                    buttonWidth: 200,
                    child: const Text('EFT Payment'),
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
