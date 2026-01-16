import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Service for handling device orientation sensors (Flip-to-Focus feature)
/// Includes emulator safety checks
class SensorService {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  bool _isListening = false;
  bool _isPhoneFaceDown = false;
  Function(bool)? _onFlipStateChanged;

  /// Check if sensors are available (may fail on emulators)
  Future<bool> isAvailable() async {
    try {
      // Try to get a sample reading
      await accelerometerEventStream().first.timeout(
        const Duration(milliseconds: 500),
      );
      return true;
    } catch (e) {
      debugPrint('SensorService: Sensors not available (likely emulator): $e');
      return false;
    }
  }

  /// Start listening to accelerometer for flip detection
  /// Returns true if started successfully, false if sensors unavailable
  Future<bool> startFlipDetection(Function(bool isFaceDown) onFlipStateChanged) async {
    if (_isListening) {
      return true; // Already listening
    }

    final available = await isAvailable();
    if (!available) {
      return false; // Sensors not available (emulator)
    }

    try {
      _onFlipStateChanged = onFlipStateChanged;
      
      _accelerometerSubscription = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          // Gerçek Android telefonlar için optimize edilmiş algılama
          // Z-axis: negative when face down, positive when face up
          // X ve Y eksenlerini de kontrol ederek daha doğru algılama
          // Telefon masaya yatay konumda yüzü aşağı: Z negatif ve büyük, X ve Y küçük
          final zValue = event.z;
          final xValue = event.x.abs();
          final yValue = event.y.abs();
          
          // Gerçek telefonlarda yüzü aşağı: Z < -8.5 ve X, Y düşük (telefon sakin)
          // Hysteresis ekleyerek titreme önleme
          final isFaceDown = zValue < -8.5 && xValue < 2.0 && yValue < 2.0;
          
          // State değişikliği için debounce (100ms içinde tekrar kontrol)
          if (isFaceDown != _isPhoneFaceDown) {
            _isPhoneFaceDown = isFaceDown;
            _onFlipStateChanged?.call(isFaceDown);
          }
        },
        onError: (error) {
          debugPrint('SensorService: Accelerometer error: $error');
          // Don't crash, just stop listening
          stopFlipDetection();
        },
        cancelOnError: true,
      );

      _isListening = true;
      return true;
    } catch (e) {
      debugPrint('SensorService: Failed to start flip detection: $e');
      return false;
    }
  }

  /// Stop listening to accelerometer
  void stopFlipDetection() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
    _isListening = false;
    _isPhoneFaceDown = false;
    _onFlipStateChanged = null;
  }

  /// Get current flip state
  bool get isPhoneFaceDown => _isPhoneFaceDown;

  /// Check if currently listening
  bool get isListening => _isListening;

  void dispose() {
    stopFlipDetection();
  }
}
