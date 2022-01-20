import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubits.dart';

import 'package:ui_peripheral_agent_example/app/app_config.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/pages/home_page/home_page.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  Future<void> openSession(
      UiPeripheralAgent peripheralAgent, AppConfig appConfig) async {
    await peripheralAgent.openSession(
      appConfig.peripheralSessionId,
      [
        appConfig.printerIdentifier,
        appConfig.scannerIdentifier,
        appConfig.eftIdentifier,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var appConfig = AppConfig.of(context);

    var peripheralAgent = UiPeripheralAgent();
    peripheralAgent.initialise();

    // Initialise the cubits and start them listening for PA events
    var paCubit = PeripheralCubit(
      peripheralAgent,
      appConfig.peripheralSessionId,
    );
    var printerCubit = PrinterCubit(
      peripheralAgent,
      appConfig.peripheralSessionId,
      appConfig.printerIdentifier,
    );
    var scannerCubit = ScannerCubit(
      peripheralAgent,
      appConfig.peripheralSessionId,
      appConfig.scannerIdentifier,
    );
    var eftCubit = EFTCubit(
      peripheralAgent,
      appConfig.peripheralSessionId,
      appConfig.eftIdentifier,
    );

    paCubit.listenForEvents();
    printerCubit.listenForEvents();
    scannerCubit.listenForEvents();
    eftCubit.listenForEvents();

    // Open a new session
    openSession(peripheralAgent, appConfig);

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(
          // Session management
          value: paCubit,
        ),
        BlocProvider.value(
          // Printing
          value: printerCubit,
        ),
        BlocProvider.value(
          // Scanning
          value: scannerCubit,
        ),
        BlocProvider.value(
          // Scanning
          value: eftCubit,
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const HomePage(),
        onGenerateRoute: AppRouting.onGenerateRoute,
        theme: UiuxTheme.defaultTheme,
      ),
    );
  }
}
