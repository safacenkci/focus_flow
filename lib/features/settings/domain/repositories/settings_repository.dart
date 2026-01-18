import '../entities/app_settings.dart';

abstract class SettingsRepository {
  AppSettings getSettings();
  Future<void> updateDarkMode(bool isDark);
  Future<void> updateVibration(bool isEnabled);
  Future<void> updateNotifications(bool isEnabled);
  Future<void> clearAllData();
}
