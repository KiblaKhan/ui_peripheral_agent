import 'package:flutter/material.dart';

import 'app_exceptions.dart';

// coverage:ignore-file
class AppRouting {
  AppRouting._();

  static const String scanning = '/basket';
  static const String printing = '/checkout';

  static Map<String, WidgetBuilder> define() {
    return {
      // scanning: (context) => const ScanningPage(),
      // printing: (context) => const PrintingPage(),
    };
  }

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      // case scanning:
      //   return MaterialPageRoute(builder: (_) => const ScanningPage());
      // case printing:
      //   return MaterialPageRoute(builder: (_) => const PrintingPage());
      default:
        throw const NoRouteException('Invalid Route Specified');
    }
  }
}
