import 'package:equatable/equatable.dart';
import '../../domain/entities/app_settings.dart';

enum SettingsStatus { initial, loading, success, failure }

class SettingsState extends Equatable {
  final SettingsStatus status;
  final AppSettings settings;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings = const AppSettings(
      isDarkMode: false,
      isVibrationEnabled: true,
      areNotificationsEnabled: true,
    ),
  });

  SettingsState copyWith({
    SettingsStatus? status,
    AppSettings? settings,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
    );
  }

  @override
  List<Object?> get props => [status, settings];
}
