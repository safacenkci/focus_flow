import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class SettingsStarted extends SettingsEvent {}

class SettingsDarkModeToggled extends SettingsEvent {
  final bool isDark;
  const SettingsDarkModeToggled(this.isDark);
  @override
  List<Object?> get props => [isDark];
}

class SettingsVibrationToggled extends SettingsEvent {
  final bool isEnabled;
  const SettingsVibrationToggled(this.isEnabled);
  @override
  List<Object?> get props => [isEnabled];
}

class SettingsNotificationsToggled extends SettingsEvent {
  final bool isEnabled;
  const SettingsNotificationsToggled(this.isEnabled);
  @override
  List<Object?> get props => [isEnabled];
}

class SettingsResetData extends SettingsEvent {}
