import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repository;

  SettingsBloc({required SettingsRepository repository})
      : _repository = repository,
        super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<SettingsDarkModeToggled>(_onDarkModeToggled);
    on<SettingsVibrationToggled>(_onVibrationToggled);
    on<SettingsNotificationsToggled>(_onNotificationsToggled);
    on<SettingsResetData>(_onResetData);
  }

  void _onStarted(SettingsStarted event, Emitter<SettingsState> emit) {
    emit(state.copyWith(status: SettingsStatus.loading));
    try {
      final settings = _repository.getSettings();
      emit(state.copyWith(
        status: SettingsStatus.success,
        settings: settings,
      ));
    } catch (_) {
      emit(state.copyWith(status: SettingsStatus.failure));
    }
  }

  Future<void> _onDarkModeToggled(
    SettingsDarkModeToggled event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.updateDarkMode(event.isDark);
    emit(state.copyWith(
      settings: state.settings.copyWith(isDarkMode: event.isDark),
    ));
  }

  Future<void> _onVibrationToggled(
    SettingsVibrationToggled event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.updateVibration(event.isEnabled);
    emit(state.copyWith(
      settings: state.settings.copyWith(isVibrationEnabled: event.isEnabled),
    ));
  }

  Future<void> _onNotificationsToggled(
    SettingsNotificationsToggled event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.updateNotifications(event.isEnabled);
    emit(state.copyWith(
      settings:
          state.settings.copyWith(areNotificationsEnabled: event.isEnabled),
    ));
  }

  Future<void> _onResetData(
    SettingsResetData event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await _repository.clearAllData();
      // After clearing, we might want to reload default settings
      // or just keep the current state (since clearing might wipe settings too)
      // Ideally, re-initialize defaults.
      final settings =
          _repository.getSettings(); // This will get defaults if box is empty
      emit(state.copyWith(settings: settings));
    } catch (_) {
      // Handle error
    }
  }
}
