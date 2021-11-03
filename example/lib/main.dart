import 'package:flutter/material.dart';
import 'package:ui_peripheral_agent_example/app/app.dart';
import 'app/app_bloc_observer.dart';
import 'package:bloc/bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const App());
  Bloc.observer = AppBlocObserver();
}
