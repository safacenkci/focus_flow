import '../services/storage_service.dart';
import '../../features/premium/data/purchase_manager.dart';

class GamificationService {
  final StorageService _storage;
  final PurchaseManager _purchaseManager;
  
  static const int XP_PER_SESSION = 25;
  static const int XP_PER_LEVEL = 100;
  static const int XP_BOOST_MULTIPLIER = 2; // Premium only

  GamificationService(this._storage, this._purchaseManager);

  // --- XP Management ---
  int get currentXP => _storage.currentXP;
  
  Future<void> addXP(int amount) async {
    final baseAmount = amount;
    final finalAmount = _purchaseManager.isPremium 
        ? baseAmount * XP_BOOST_MULTIPLIER 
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
    await addXP(XP_PER_SESSION);
  }

  // --- Level Calculation ---
  int getLevel(int xp) {
    if (xp < XP_PER_LEVEL) return 1;
    return (xp / XP_PER_LEVEL).floor() + 1;
  }

  int get currentLevel => getLevel(currentXP);
  
  int get xpForCurrentLevel {
    return (currentLevel - 1) * XP_PER_LEVEL;
  }
  
  int get xpForNextLevel {
    return currentLevel * XP_PER_LEVEL;
  }
  
  double get levelProgress {
    if (currentLevel == 1 && currentXP == 0) return 0.0;
    final xpInCurrentLevel = currentXP - xpForCurrentLevel;
    final xpNeededForNext = XP_PER_LEVEL;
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
