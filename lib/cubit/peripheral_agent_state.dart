part of 'peripheral_agent_cubit.dart';

abstract class PeripheralAgentState extends Equatable {
  const PeripheralAgentState();

  @override
  List<Object> get props => [];
}

class PeripheralAgentInitial extends PeripheralAgentState {}

class PeripheralAgentPrinterOnline extends PeripheralAgentState {}

class PeripheralAgentPrinterOffline extends PeripheralAgentState {}

class PeripheralAgentScannerOnline extends PeripheralAgentState {}

class PeripheralAgentScannerOffline extends PeripheralAgentState {}

class PeripheralAgentScannerResult extends PeripheralAgentState {
  const PeripheralAgentScannerResult(this.symbology, this.barcode);

  final String symbology;
  final String barcode;
  @override
  List<Object> get props => [symbology, barcode];
}
