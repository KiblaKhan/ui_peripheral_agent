import 'package:flutter/cupertino.dart';

class AppConfig extends InheritedWidget {
  const AppConfig({
    Key? key,
    required this.appName,
    required this.scannerIdentifier,
    required this.peripheralSessionId,
    required this.printerIdentifier,
    required this.eftIdentifier,
    required Widget child,
  }) : super(key: key, child: child);

  final String appName;
  final String scannerIdentifier;
  final String peripheralSessionId;
  final String printerIdentifier;
  final String eftIdentifier;

  static AppConfig of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppConfig>() as AppConfig;
  }

  @override
  updateShouldNotify(InheritedWidget oldWidget) => false;
}
