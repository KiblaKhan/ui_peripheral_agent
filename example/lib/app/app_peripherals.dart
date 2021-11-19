import 'package:ui_peripheral_agent/cubit/peripheral_cubit.dart';

class PrinterCubit extends PeripheralCubit {
  PrinterCubit(peripheralAgent, peripheralId, sessionId)
      : super(peripheralAgent, peripheralId, sessionId);
}

class ScannerCubit extends PeripheralCubit {
  ScannerCubit(peripheralAgent, peripheralId, sessionId)
      : super(peripheralAgent, peripheralId, sessionId);
}
