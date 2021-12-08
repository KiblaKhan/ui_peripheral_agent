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

  @override
  Widget build(BuildContext context) {
    var appConfig = AppConfig.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // Session management
          create: (context) => PeripheralCubit(
            UiPeripheralAgent(),
            UiPeripheralAgent.generalPeripheral,
            appConfig.peripheralSessionId,
          ),
          lazy: false,
        ),
        BlocProvider(
          // Printing
          create: (context) => PrinterCubit(
            UiPeripheralAgent(),
            appConfig.printerIdentifier,
            appConfig.peripheralSessionId,
          ),
          lazy: false,
        ),
        BlocProvider(
          // Scanning
          create: (context) => ScannerCubit(
            UiPeripheralAgent(),
            appConfig.scannerIdentifier,
            appConfig.peripheralSessionId,
          ),
          lazy: false,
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
