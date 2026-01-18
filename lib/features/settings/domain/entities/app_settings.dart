import 'package:equatable/equatable.dart';

class AppSettings extends Equatable {
  final bool isDarkMode;
  final bool isVibrationEnabled;
  final bool areNotificationsEnabled;

  const AppSettings({
    required this.isDarkMode,
    required this.isVibrationEnabled,
    required this.areNotificationsEnabled,
  });

  @override
  List<Object?> get props =>
      [isDarkMode, isVibrationEnabled, areNotificationsEnabled];

  AppSettings copyWith({
    bool? isDarkMode,
    bool? isVibrationEnabled,
    bool? areNotificationsEnabled,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isVibrationEnabled: isVibrationEnabled ?? this.isVibrationEnabled,
      areNotificationsEnabled:
          areNotificationsEnabled ?? this.areNotificationsEnabled,
    );
  }
}
