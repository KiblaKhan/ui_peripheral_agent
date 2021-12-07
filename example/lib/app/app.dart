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
    var appConfig = AppConfig.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PrinterCubit(
            UiPeripheralAgent(),
            appConfig.printerIdentifier,
            appConfig.peripheralSessionId,
          ),
          lazy: false,
        ),
        BlocProvider(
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
