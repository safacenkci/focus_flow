import '../services/storage_service.dart';
import '../../features/premium/data/purchase_manager.dart';

class GamificationService {
  final StorageService _storage;
  final PurchaseManager _purchaseManager;

  static const int xpPerSession = 50;
  static const int xpPerLevel = 500;
  static const double xpBoostMultiplier = 1.5; // Premium only

  GamificationService(this._storage, this._purchaseManager);

  // --- XP Management ---
  int get currentXP => _storage.currentXP;

  Future<void> addXP(int amount) async {
    final baseAmount = amount;
    final finalAmount = _purchaseManager.isPremium
        ? (baseAmount * xpBoostMultiplier).round()
        : baseAmount;

    final newXP = currentXP + finalAmount;
    await _storage.setCurrentXP(newXP);

    // Check for level up
    final oldLevel = getLevel(currentXP);
    final newLevel = getLevel(newXP);

    if (newLevel > oldLevel) {
      await _storage.setCurrentLevel(newLevel);
    }
  }

  Future<void> awardSessionXP() async {
    await addXP(xpPerSession);
  }

  // --- Level Calculation ---
  int getLevel(int xp) {
    if (xp < xpPerLevel) return 1;
    return (xp / xpPerLevel).floor() + 1;
  }

  int get currentLevel => getLevel(currentXP);

  int get xpForCurrentLevel {
    return (currentLevel - 1) * xpPerLevel;
  }

  int get xpForNextLevel {
    return currentLevel * xpPerLevel;
  }

  double get levelProgress {
    if (currentLevel == 1 && currentXP == 0) return 0.0;
    final xpInCurrentLevel = currentXP - xpForCurrentLevel;
    const xpNeededForNext = xpPerLevel;
    return (xpInCurrentLevel / xpNeededForNext).clamp(0.0, 1.0);
  }

  String get levelTitle {
    if (currentLevel <= 5) return "Başlangıç";
    if (currentLevel <= 10) return "Odaklanmış";
    if (currentLevel <= 20) return "Disiplinli";
    if (currentLevel <= 30) return "Usta";
    if (currentLevel <= 50) return "Efsane";
    return "Aşkın";
  }

  // --- Streaks ---
  int get currentStreak => _storage.currentStreak;

  Future<void> updateStreak() async {
    final lastSessionDate = _storage.lastSessionDate;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    if (lastSessionDate == null) {
      // First session ever
      await _storage.setLastSessionDate(todayDate);
      await _storage.setCurrentStreak(1);
      return;
    }

    final lastDate = DateTime(
      lastSessionDate.year,
      lastSessionDate.month,
      lastSessionDate.day,
    );

    final difference = todayDate.difference(lastDate).inDays;

    if (difference == 0) {
      // Same day, don't increment
      return;
    } else if (difference == 1) {
      // Consecutive day, increment streak
      await _storage.setCurrentStreak(currentStreak + 1);
    } else {
      // Streak broken, reset to 1
      await _storage.setCurrentStreak(1);
    }

    await _storage.setLastSessionDate(todayDate);
  }

  // --- Historical Streaks (Premium Only) ---
  List<Map<String, dynamic>> getHistoricalStreaks() {
    if (!_purchaseManager.isPremium) {
      return [];
    }
    return _storage.getHistoricalStreaks();
  }

  int get longestStreak {
    if (!_purchaseManager.isPremium) {
      return currentStreak; // Free users only see current
    }
    return _storage.longestStreak;
  }
}
