import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/sensor_service.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/services/audio_service.dart' as audio;
import '../../../../injection_container.dart';
import '../../../premium/data/purchase_manager.dart';
import '../../../premium/presentation/widgets/paywall_widget.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late int _workDuration;
  late int _breakDuration;
  bool _soundEnabled = true;
  bool _flipToFocusEnabled = false;
  bool _sensorsAvailable = false;

  @override
  void initState() {
    super.initState();
    final storage = sl<StorageService>();
    _workDuration = storage.workDuration;
    _breakDuration = storage.breakDuration;
    _flipToFocusEnabled = storage.flipToFocusEnabled;
    // Check sensor availability
    _checkSensorAvailability();
  }

  Future<void> _checkSensorAvailability() async {
    final sensorService = SensorService();
    final available = await sensorService.isAvailable();
    setState(() {
      _sensorsAvailable = available;
    });
  }

  void _showPaywall() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PaywallWidget(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = sl<PurchaseManager>().isPremium;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Timer Settings ---
          const Text('Zamanlayıcı Süresi', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          const SizedBox(height: 10),
          _buildDurationTile(
            title: 'Çalışma Süresi',
            value: _workDuration,
            min: 15,
            max: 60,
            isLocked: !isPremium,
            onChanged: (val) {
              setState(() => _workDuration = val.toInt());
              sl<StorageService>().setWorkDuration(val.toInt());
            },
          ),
          _buildDurationTile(
            title: 'Mola Süresi',
            value: _breakDuration,
            min: 5,
            max: 20,
            isLocked: !isPremium,
            onChanged: (val) {
              setState(() => _breakDuration = val.toInt());
              sl<StorageService>().setBreakDuration(val.toInt());
            },
          ),

          const Divider(height: 30),

          // --- Sound Settings ---
          const Text('Ses & Ortam', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          SwitchListTile(
            title: const Text('Sesleri Etkinleştir'),
            value: _soundEnabled,
            onChanged: (val) {
              setState(() => _soundEnabled = val);
              sl<AudioService>().setSoundEnabled(val);
            },
          ),
          if (_soundEnabled)
            ListTile(
              title: const Text('Ortam Sesi (Döngü)'),
              subtitle: Text(isPremium ? 'Ses seç' : 'Premium Gerekli'),
              trailing: isPremium 
                  ? const Icon(Icons.arrow_forward_ios, size: 16) 
                  : const Icon(Icons.lock, size: 16),
              onTap: () {
                if (!isPremium) {
                  _showPaywall();
                } else {
                  _showAmbientSelectionDialog();
                }
              },
            ),

          const Divider(height: 30),

          // --- Advanced Features (Premium) ---
          const Text('Gelişmiş Özellikler', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          SwitchListTile(
            title: const Text('Çevirerek Başlat'),
            subtitle: Text(
              _sensorsAvailable 
                  ? 'Telefon yüzü aşağı çevrildiğinde zamanlayıcıyı başlat'
                  : 'Sensörler mevcut değil (emülatörde çalışmayabilir)',
            ),
            value: _flipToFocusEnabled,
            onChanged: (val) {
              if (!isPremium) {
                _showPaywall();
                return;
              }
              setState(() => _flipToFocusEnabled = val);
              sl<StorageService>().setFlipToFocusEnabled(val);
            },
            secondary: isPremium 
                ? const Icon(Icons.flip_camera_android)
                : const Icon(Icons.lock),
          ),

          const Divider(height: 30),

          // --- Appearance ---
          const Text('Görünüm', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          SwitchListTile(
            title: const Text('Karanlık Mod'),
            subtitle: const Text('OLED ekranlar için gerçek siyah'),
            value: isDark,
            onChanged: (val) {
              context.read<ThemeCubit>().toggleTheme(val);
            },
          ),
          
          const Divider(height: 30),
          
          // --- Legal & About ---
           const Text('Hakkında', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
           ListTile(
             leading: const Icon(Icons.restore),
             title: const Text('Satın Alımları Geri Yükle'),
             onTap: () async {
               final success = await sl<PurchaseManager>().restorePurchases();
               if (success && mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text('Satın alımlar başarıyla geri yüklendi')),
                 );
               }
             },
           ),
           ListTile(
             leading: const Icon(Icons.privacy_tip),
             title: const Text('Gizlilik Politikası'),
             onTap: _launchPrivacyPolicy,
           ),
           ListTile(
             leading: const Icon(Icons.info),
             title: const Text('Uygulama Hakkında'),
             onTap: _showAboutDialog,
           ),
        ],
      ),
    );
  }

  Future<void> _launchPrivacyPolicy() async {
    final Uri url = Uri.parse('https://your-privacy-policy-url.com');
    if (!await launchUrl(url)) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Gizlilik politikası açılamadı')),
         );
      }
    }
  }

  Future<void> _showAboutDialog() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('FocusFlow Hakkında'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sürüm: ${packageInfo.version}'),
            Text('Yapı Numarası: ${packageInfo.buildNumber}'),
            const SizedBox(height: 10),
            const Text('© 2024 FocusFlow'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tamam')),
        ],
      ),
    );
  }

  Widget _buildDurationTile({
    required String title,
    required int value,
    required double min,
    required double max,
    required bool isLocked,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            if (isLocked) const Icon(Icons.lock, size: 16, color: Colors.grey),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: value.toDouble(),
                min: min,
                max: max,
                divisions: (max - min).toInt(),
                label: '$value dk',
                onChanged: isLocked ? null : onChanged, // Disabled if locked
              ),
            ),
            SizedBox(
              width: 50,
              child: Text('$value dk', textAlign: TextAlign.end),
            ),
          ],
        ),
        if (isLocked)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
            child: GestureDetector(
              onTap: _showPaywall,
              child: const Text(
                'Süreyi ayarlamak için yükselt',
                style: TextStyle(color: Colors.deepPurple, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  void _showAmbientSelectionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ortam Seç'),
        children: [
          _ambientOption(ctx, 'Yok', null),
          _ambientOption(ctx, 'Yağmur', 'rain'),
          _ambientOption(ctx, 'Kahve Dükkanı', 'coffee'),
          _ambientOption(ctx, 'Beyaz Gürültü', 'whitenoise'),
          _ambientOption(ctx, 'Orman', 'forest'),
          _ambientOption(ctx, 'Okyanus', 'ocean'),
        ],
      ),
    );
  }

  Widget _ambientOption(BuildContext ctx, String name, String? file) {
    return SimpleDialogOption(
      onPressed: () {
        if (file == null) {
          sl<AudioService>().stopAmbient();
        } else {
          sl<AudioService>().playAmbient(file);
        }
        Navigator.pop(ctx);
      },
      child: Text(name),
    );
  }
}
