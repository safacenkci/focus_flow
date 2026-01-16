import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  final AudioPlayer _effectPlayer = AudioPlayer(); // For alarms
  final AudioPlayer _ambientPlayer = AudioPlayer(); // For looping background sounds

  bool _isSoundEnabled = true;
  String? _currentAmbientSound;
  double _ambientVolume = 1.0; // 0.0 to 1.0

  // Ücretsiz ambient sound URL'leri
  // Not: Bu URL'ler örnek URL'lerdir. Production'da kendi CDN'inizi veya lisanslı ses kütüphanenizi kullanın.
  // Gerçek URL'ler için: https://freesound.org, https://orangefreesounds.com, https://www.zapsplat.com gibi sitelerden indirebilirsiniz
  // Alternatif: Local asset dosyalarını kullan (önerilen) - assets/sounds/ klasörüne ses dosyalarını ekleyin
  static const Map<String, String> _ambientSoundUrls = {
    // Ücretsiz ambient sound kaynakları
    // Production'da bu URL'leri kendi CDN'inizdeki dosyalarla değiştirin
    // Örnek URL'ler - gerçek ses dosyalarınızla değiştirin:
    'rain': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3', // Gerçek yağmur sesi URL'i ile değiştirin
    'coffee': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3', // Gerçek kahve dükkanı sesi ile değiştirin
    'whitenoise': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3', // Gerçek beyaz gürültü ile değiştirin
    'forest': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3', // Gerçek orman sesi ile değiştirin
    'ocean': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3', // Gerçek okyanus sesi ile değiştirin
  };

  void setSoundEnabled(bool enabled) {
    _isSoundEnabled = enabled;
    if (!enabled) {
      stopAmbient();
      _effectPlayer.stop();
    }
  }

  Future<void> playAlarm() async {
    if (!_isSoundEnabled) return;
    try {
      // Ensure you have 'assets/sounds/alarm.mp3'
      await _effectPlayer.setReleaseMode(ReleaseMode.release);
      await _effectPlayer.play(AssetSource('sounds/alarm.mp3'), mode: PlayerMode.lowLatency);
    } catch (e) {
      // Handle asset not found
      debugPrint('AudioService: Alarm sound not found: $e');
    }
  }

  /// Ortam sesi oynat (internet veya local)
  /// soundFileName: 'rain', 'coffee', 'whitenoise', 'forest', 'ocean' veya local dosya adı
  Future<void> playAmbient(String soundFileName) async {
    if (!_isSoundEnabled) return;
    
    // Önce mevcut sesi durdur
    await stopAmbient();
    
    try {
      await _ambientPlayer.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer.setVolume(_ambientVolume); // Set volume
      
      // Önce local asset'ten dene (eğer .mp3 uzantısı varsa)
      if (soundFileName.endsWith('.mp3')) {
        try {
          await _ambientPlayer.play(AssetSource('sounds/$soundFileName'));
          _currentAmbientSound = soundFileName;
          return;
        } catch (e) {
          debugPrint('AudioService: Local file not found: $soundFileName');
        }
      }
      
      // İnternetten indir ve oynat
      final url = _ambientSoundUrls[soundFileName];
      if (url != null) {
        final filePath = await _downloadAndCacheSound(soundFileName, url);
        if (filePath != null) {
          await _ambientPlayer.play(DeviceFileSource(filePath));
          _currentAmbientSound = soundFileName;
        } else {
          debugPrint('AudioService: Failed to download sound: $soundFileName');
        }
      } else {
        debugPrint('AudioService: Sound URL not found for: $soundFileName');
      }
    } catch (e) {
      debugPrint('AudioService: Failed to play ambient sound: $e');
    }
  }

  /// Set ambient sound volume (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    _ambientVolume = volume.clamp(0.0, 1.0);
    await _ambientPlayer.setVolume(_ambientVolume);
  }

  /// Get current ambient volume
  double get volume => _ambientVolume;

  /// Ses dosyasını internetten indir ve cache'le
  Future<String?> _downloadAndCacheSound(String soundName, String url) async {
    try {
      final directory = await getApplicationCacheDirectory();
      final soundDir = Directory('${directory.path}/sounds');
      if (!await soundDir.exists()) {
        await soundDir.create(recursive: true);
      }
      
      final filePath = '${soundDir.path}/$soundName.mp3';
      final file = File(filePath);
      
      // Eğer dosya zaten varsa, direkt kullan
      if (await file.exists()) {
        return filePath;
      }
      
      // İnternetten indir
      debugPrint('AudioService: Downloading sound from: $url');
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        debugPrint('AudioService: Sound downloaded and cached: $filePath');
        return filePath;
      } else {
        debugPrint('AudioService: Failed to download sound. Status code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('AudioService: Error downloading sound: $e');
      return null;
    }
  }

  /// Mevcut ortam seslerinin listesini döndür
  static List<String> getAvailableAmbientSounds() {
    return _ambientSoundUrls.keys.toList();
  }

  /// Mevcut ortam sesi adını döndür
  String? get currentAmbientSound => _currentAmbientSound;

  Future<void> stopAmbient() async {
    await _ambientPlayer.stop();
  }

  Future<void> stop() async {
    await _effectPlayer.stop();
    await _ambientPlayer.stop();
  }

  Future<void> stopAll() async {
    await _effectPlayer.stop();
    await _ambientPlayer.stop();
  }
}
