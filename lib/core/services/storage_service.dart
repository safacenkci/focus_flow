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

  Future<void> saveTimerState(
      {required bool isRunning, required bool isWorkTime}) async {
    final box = Hive.box(settingsBoxName);
    await box.put('timerIsRunning', isRunning);
    await box.put('timerIsWorkTime', isWorkTime);
  }

  bool get wasTimerRunning =>
      Hive.box(settingsBoxName).get('timerIsRunning', defaultValue: false);
  bool get wasWorkTime =>
      Hive.box(settingsBoxName).get('timerIsWorkTime', defaultValue: true);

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

  // --- Gamification ---
  int get currentXP {
    final box = Hive.box(settingsBoxName);
    return box.get('currentXP', defaultValue: 0);
  }

  Future<void> setCurrentXP(int xp) async {
    final box = Hive.box(settingsBoxName);
    await box.put('currentXP', xp);
  }

  int get currentLevel {
    final box = Hive.box(settingsBoxName);
    return box.get('currentLevel', defaultValue: 1);
  }

  Future<void> setCurrentLevel(int level) async {
    final box = Hive.box(settingsBoxName);
    await box.put('currentLevel', level);
  }

  int get currentStreak {
    final box = Hive.box(settingsBoxName);
    return box.get('currentStreak', defaultValue: 0);
  }

  Future<void> setCurrentStreak(int streak) async {
    final box = Hive.box(settingsBoxName);
    await box.put('currentStreak', streak);
  }

  DateTime? get lastSessionDate {
    final box = Hive.box(settingsBoxName);
    final String? val = box.get('lastSessionDate');
    return val != null ? DateTime.parse(val) : null;
  }

  Future<void> setLastSessionDate(DateTime date) async {
    final box = Hive.box(settingsBoxName);
    await box.put('lastSessionDate', date.toIso8601String());
  }

  int get longestStreak {
    final box = Hive.box(settingsBoxName);
    return box.get('longestStreak', defaultValue: 0);
  }

  Future<void> updateLongestStreak(int streak) async {
    final box = Hive.box(settingsBoxName);
    final current = longestStreak;
    if (streak > current) {
      await box.put('longestStreak', streak);
    }
  }

  List<Map<String, dynamic>> getHistoricalStreaks() {
    final box = Hive.box(settingsBoxName);
    final List<dynamic>? data = box.get('historicalStreaks');
    if (data == null) return [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> saveHistoricalStreak(Map<String, dynamic> streakData) async {
    final box = Hive.box(settingsBoxName);
    final List<dynamic> streaks =
        box.get('historicalStreaks', defaultValue: <dynamic>[]);
    streaks.add(streakData);
    await box.put('historicalStreaks', streaks);
  }

  // --- Heatmap Data ---
  Future<void> saveSessionTimestamp(DateTime timestamp) async {
    final box = Hive.box(sessionBoxName);
    final List<dynamic> timestamps =
        box.get('sessionTimestamps', defaultValue: <dynamic>[]);
    timestamps.add(timestamp.toIso8601String());
    await box.put('sessionTimestamps', timestamps);
  }

  List<DateTime> getSessionTimestamps() {
    final box = Hive.box(sessionBoxName);
    final List<dynamic>? timestamps = box.get('sessionTimestamps');
    if (timestamps == null) return [];
    return timestamps.map((e) => DateTime.parse(e as String)).toList();
  }

  // --- Flip to Focus Setting ---
  bool get flipToFocusEnabled {
    final box = Hive.box(settingsBoxName);
    return box.get('flipToFocusEnabled', defaultValue: false);
  }

  Future<void> setFlipToFocusEnabled(bool enabled) async {
    final box = Hive.box(settingsBoxName);
    await box.put('flipToFocusEnabled', enabled);
  }

  // --- New Settings Features ---
  bool get vibrationEnabled {
    final box = Hive.box(settingsBoxName);
    return box.get('vibrationEnabled', defaultValue: true);
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    final box = Hive.box(settingsBoxName);
    await box.put('vibrationEnabled', enabled);
  }

  bool get notificationsEnabled {
    final box = Hive.box(settingsBoxName);
    return box.get('notificationsEnabled', defaultValue: true);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final box = Hive.box(settingsBoxName);
    await box.put('notificationsEnabled', enabled);
  }

  // --- DANGER ZONE ---
  Future<void> clearAllData() async {
    final settingsBox = Hive.box(settingsBoxName);
    final sessionBox = Hive.box(sessionBoxName);

    await settingsBox.clear();
    await sessionBox.clear();

    // Re-initialize critical defaults if necessary (or rely on getters' default values)
  }
}
