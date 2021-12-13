part of 'peripheral_cubit.dart';

abstract class PeripheralState extends Equatable {
  const PeripheralState();

  @override
  List<Object> get props => [];
}

class PeripheralsAvailable extends PeripheralState {}

class PeripheralInitial extends PeripheralState {}

class PeripheralOpened extends PeripheralState {}

class PeripheralClosed extends PeripheralState {}

class PeripheralClaimed extends PeripheralState {}

class PeripheralReleased extends PeripheralState {}

class PeripheralEnabled extends PeripheralState {}

class PeripheralDisabled extends PeripheralState {}

class PeripheralEvent extends PeripheralState {}

class SessionState extends PeripheralState {}

class SessionOpened extends SessionState {}

class SessionClosed extends SessionState {}
