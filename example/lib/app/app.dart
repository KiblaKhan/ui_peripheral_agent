import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_peripheral_agent/ui_peripheral_agent.dart';
import 'package:ui_peripheral_agent/cubit/peripheral_agent_cubit.dart';

import 'package:ui_peripheral_agent_example/app/app_routing.dart';
import 'package:ui_peripheral_agent_example/pages/home_page/home_page.dart';
import 'package:ui_peripheral_agent_example/theme/theme.dart';

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var _uiPeripheralAgent = UiPeripheralAgent();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PeripheralAgentCubit(_uiPeripheralAgent),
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
