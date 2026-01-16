import 'storage_service.dart';

class TimerService {
  final StorageService _storageService;

  TimerService(this._storageService);

  Future<void> startTimer(int durationSeconds, bool isWorkTime) async {
    final endTime = DateTime.now().add(Duration(seconds: durationSeconds));
    await _storageService.saveTargetEndTime(endTime);
    await _storageService.saveTimerState(isRunning: true, isWorkTime: isWorkTime);
  }

  Future<void> stopTimer() async {
    await _storageService.saveTargetEndTime(null);
    await _storageService.saveTimerState(isRunning: false, isWorkTime: _storageService.wasWorkTime);
  }

  /// Returns remaining seconds if timer was running and hasn't finished.
  /// Returns 0 if finished.
  /// Returns null if not running.
  int? calculateRemainingTime() {
    if (!_storageService.wasTimerRunning) return null;

    final target = _storageService.getTargetEndTime();
    if (target == null) return null;

    final now = DateTime.now();
    final difference = target.difference(now).inSeconds;

    if (difference <= 0) {
      // Timer finished while in background
      return 0;
    }
    return difference;
  }
}
