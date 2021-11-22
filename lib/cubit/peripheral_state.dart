part of 'peripheral_cubit.dart';

abstract class PeripheralState extends Equatable {
  const PeripheralState();

  @override
  List<Object> get props => [];
}

class PeripheralInitial extends PeripheralState {}

class PeripheralOpened extends PeripheralState {}

class PeripheralClosed extends PeripheralState {}

class PeripheralClaimed extends PeripheralState {}

class PeripheralReleased extends PeripheralState {}

class PeripheralEnabled extends PeripheralState {}

class PeripheralDisabled extends PeripheralState {}

class PeripheralEvent extends PeripheralState {}

class ScannerData extends PeripheralEvent {
  ScannerData(this.symbology, this.barcode);

  final String symbology;
  final String barcode;
  @override
  List<Object> get props => [symbology, barcode];
}

class SessionOpened extends PeripheralState {}

class SessionClosed extends PeripheralState {}
