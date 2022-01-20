import 'package:flutter/material.dart';
import 'package:ui_peripheral_agent_example/pages/home_page/home_page.dart';
import 'package:ui_peripheral_agent_example/pages/printing_page/printing.dart';
import 'package:ui_peripheral_agent_example/pages/scanning_page/scanning.dart';
import 'package:ui_peripheral_agent_example/pages/payment_page/payment.dart';

import 'app_exceptions.dart';

class AppRouting {
  AppRouting._();

  static const String scanning = '/scanning';
  static const String home = '/home';
  static const String printing = '/printing';
  static const String payment = '/payment';

  static Map<String, WidgetBuilder> define() {
    return {
      scanning: (context) => const ScanningPage(),
      home: (context) => const HomePage(),
      printing: (context) => const PrintingPage(),
      payment: (context) => const PaymentPage(),
    };
  }

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case scanning:
        return MaterialPageRoute(builder: (_) => const ScanningPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case printing:
        return MaterialPageRoute(builder: (_) => const PrintingPage());
      case payment:
        return MaterialPageRoute(builder: (_) => const PaymentPage());
      default:
        throw const NoRouteException('Invalid Route Specified');
    }
  }
}
