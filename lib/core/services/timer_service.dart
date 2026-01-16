import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'storage_service.dart';

class TimerService {
  final StorageService _storageService;
  static const MethodChannel _pipChannel = MethodChannel('com.example.focus_flow/pip');
  Timer? _widgetUpdateTimer;

  TimerService(this._storageService);

  Future<void> startTimer(int durationSeconds, bool isWorkTime) async {
    final endTime = DateTime.now().add(Duration(seconds: durationSeconds));
    await _storageService.saveTargetEndTime(endTime);
    await _storageService.saveTimerState(isRunning: true, isWorkTime: isWorkTime);
    
    // Update home widget
    await _updateHomeWidget(durationSeconds, isWorkTime, true);
    
    // Start periodic widget updates
    _startWidgetUpdateTimer(durationSeconds, isWorkTime);
  }

  Future<void> stopTimer() async {
    await _storageService.saveTargetEndTime(null);
    await _storageService.saveTimerState(isRunning: false, isWorkTime: _storageService.wasWorkTime);
    
    // Update home widget
    await _updateHomeWidget(0, _storageService.wasWorkTime, false);
    
    // Stop widget update timer
    _stopWidgetUpdateTimer();
  }

  Future<void> _updateHomeWidget(int remainingSeconds, bool isWorkTime, bool isRunning) async {
    try {
      final minutes = (remainingSeconds / 60).floor();
      final seconds = remainingSeconds % 60;
      final timeString = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
      
      // HomeWidget plugin'i kullanmadan önce initialize et
      try {
        await HomeWidget.saveWidgetData<String>('timer_time', timeString);
        await HomeWidget.saveWidgetData<bool>('timer_running', isRunning);
        await HomeWidget.saveWidgetData<String>('timer_type', isWorkTime ? 'Çalışma' : 'Mola');
        await HomeWidget.updateWidget(
          name: 'FocusFlowWidgetProvider',
          androidName: 'com.example.focus_flow.FocusFlowWidgetProvider',
        );
      } on MissingPluginException {
        // Plugin henüz register edilmemiş, sessizce devam et
        // Log yok - production'da gereksiz
      } catch (e) {
        // Diğer hatalar için sadece debug modda log
        if (kDebugMode) {
          debugPrint('TimerService: Failed to update widget: $e');
        }
      }
    } catch (e) {
      // Widget might not be configured, ignore silently
      // Log yok - production'da gereksiz
    }
  }

  void _startWidgetUpdateTimer(int totalSeconds, bool isWorkTime) {
    _stopWidgetUpdateTimer();
    int remaining = totalSeconds;
    
    _widgetUpdateTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      remaining--;
      if (remaining < 0) {
        timer.cancel();
        await _updateHomeWidget(0, isWorkTime, false);
        return;
      }
      await _updateHomeWidget(remaining, isWorkTime, true);
    });
  }

  void _stopWidgetUpdateTimer() {
    _widgetUpdateTimer?.cancel();
    _widgetUpdateTimer = null;
  }

  /// Enter Picture-in-Picture mode (Premium only)
  Future<bool> enterPictureInPicture() async {
    try {
      final result = await _pipChannel.invokeMethod<bool>('enterPictureInPicture');
      return result ?? false;
    } catch (e) {
      debugPrint('TimerService: PiP not supported: $e');
      return false;
    }
  }

  /// Check if PiP is supported
  Future<bool> isPictureInPictureSupported() async {
    try {
      final result = await _pipChannel.invokeMethod<bool>('isPictureInPictureSupported');
      return result ?? false;
    } catch (e) {
      return false;
    }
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
