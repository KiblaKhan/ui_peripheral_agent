import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';

import 'package:ui_peripheral_agent_example/app/app_config.dart';
import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/app/app_peripherals.dart';
import 'package:ui_peripheral_agent_example/pages/home_page/home_page.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Open a new session with the required peripherals
    var appConfig = AppConfig.of(context);
    UiPeripheralAgent.openSession(
      appConfig.peripheralSessionId,
      [
        appConfig.printerIdentifier,
        appConfig.scannerIdentifier,
      ],
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PrinterCubit(
            UiPeripheralAgent(),
            appConfig.printerIdentifier,
            appConfig.peripheralSessionId,
          ),
        ),
        BlocProvider(
          create: (context) => ScannerCubit(
            UiPeripheralAgent(),
            appConfig.scannerIdentifier,
            appConfig.peripheralSessionId,
          ),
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
