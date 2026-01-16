import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String settingsBoxName = 'settingsBox';
  static const String sessionBoxName = 'sessionBox';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(sessionBoxName);
  }

  // --- Settings ---
  bool get isPremium {
    final box = Hive.box(settingsBoxName);
    return box.get('isPremium', defaultValue: false);
  }

  Future<void> setPremium(bool value) async {
    final box = Hive.box(settingsBoxName);
    await box.put('isPremium', value);
  }

  int get workDuration {
    final box = Hive.box(settingsBoxName);
    return box.get('workDuration', defaultValue: 25);
  }

  Future<void> setWorkDuration(int minutes) async {
    final box = Hive.box(settingsBoxName);
    await box.put('workDuration', minutes);
  }

  int get breakDuration {
    final box = Hive.box(settingsBoxName);
    return box.get('breakDuration', defaultValue: 5);
  }

  Future<void> setBreakDuration(int minutes) async {
    final box = Hive.box(settingsBoxName);
    await box.put('breakDuration', minutes);
  }

  // --- Smart Timer Persistance ---
  Future<void> saveTargetEndTime(DateTime? endTime) async {
    final box = Hive.box(settingsBoxName);
    if (endTime == null) {
      await box.delete('targetEndTime');
    } else {
      await box.put('targetEndTime', endTime.toIso8601String());
    }
  }

  DateTime? getTargetEndTime() {
    final box = Hive.box(settingsBoxName);
    final String? val = box.get('targetEndTime');
    return val != null ? DateTime.parse(val) : null;
  }

  Future<void> saveTimerState({required bool isRunning, required bool isWorkTime}) async {
    final box = Hive.box(settingsBoxName);
    await box.put('timerIsRunning', isRunning);
    await box.put('timerIsWorkTime', isWorkTime);
  }

  bool get wasTimerRunning => Hive.box(settingsBoxName).get('timerIsRunning', defaultValue: false);
  bool get wasWorkTime => Hive.box(settingsBoxName).get('timerIsWorkTime', defaultValue: true);

  // --- Sessions ---
  int get totalSessions {
    final box = Hive.box(sessionBoxName);
    return box.get('totalSessions', defaultValue: 0);
  }

  Future<void> incrementSession() async {
    final box = Hive.box(sessionBoxName);
    int current = box.get('totalSessions', defaultValue: 0);
    await box.put('totalSessions', current + 1);
    
    // Save timestamp for charts
    final history = box.get('history', defaultValue: <String, int>{});
    final today = DateTime.now().toIso8601String().split('T')[0];
    history[today] = (history[today] ?? 0) + 1;
    await box.put('history', history);
  }
  
  // --- Theme ---
  bool get isDarkMode {
    final box = Hive.box(settingsBoxName);
    return box.get('isDarkMode', defaultValue: false);
  }

  Future<void> setDarkMode(bool value) async {
    final box = Hive.box(settingsBoxName);
    await box.put('isDarkMode', value);
  }

  Map<dynamic, dynamic> getHistory() {
    final box = Hive.box(sessionBoxName);
    return box.get('history', defaultValue: {});
  }
}
