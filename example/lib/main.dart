import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ui_peripheral_agent_example/app/app.dart';
import 'package:ui_peripheral_agent_example/app/app_config.dart';

import 'app/app_bloc_observer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  var appConfiguration = const AppConfig(
    appName: 'Example App',
    peripheralSessionId: 'pa_example',
    scannerIdentifier: 'INTERNAL_IMAGER1',
    printerIdentifier: 'ZEBRA_PRINTER1',
    eftIdentifier: 'FAKE_EFT', // 'EFT_SOFTPOS'
    child: App(),
  );

  BlocOverrides.runZoned(
    () => runApp(appConfiguration),
    blocObserver: AppBlocObserver(),
  );
}
