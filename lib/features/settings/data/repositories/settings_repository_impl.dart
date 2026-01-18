import '../../../../core/services/storage_service.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final StorageService _storageService;

  SettingsRepositoryImpl(this._storageService);

  @override
  AppSettings getSettings() {
    return AppSettings(
      isDarkMode: _storageService.isDarkMode,
      isVibrationEnabled: _storageService.vibrationEnabled,
      areNotificationsEnabled: _storageService.notificationsEnabled,
    );
  }

  @override
  Future<void> updateDarkMode(bool isDark) async {
    await _storageService.setDarkMode(isDark);
  }

  @override
  Future<void> updateVibration(bool isEnabled) async {
    await _storageService.setVibrationEnabled(isEnabled);
  }

  @override
  Future<void> updateNotifications(bool isEnabled) async {
    await _storageService.setNotificationsEnabled(isEnabled);
  }

  @override
  Future<void> clearAllData() async {
    await _storageService.clearAllData();
  }
}
