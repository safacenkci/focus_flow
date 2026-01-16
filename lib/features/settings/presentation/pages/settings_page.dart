import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/theme_cubit.dart';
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

  @override
  void initState() {
    super.initState();
    final storage = sl<StorageService>();
    _workDuration = storage.workDuration;
    _breakDuration = storage.breakDuration;
    // Assume sound enabled by default or add persistence for it too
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
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Timer Settings ---
          const Text('Timer Duration', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          const SizedBox(height: 10),
          _buildDurationTile(
            title: 'Work Duration',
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
            title: 'Break Duration',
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
          const Text('Sound & Ambiance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          SwitchListTile(
            title: const Text('Enable Sounds'),
            value: _soundEnabled,
            onChanged: (val) {
              setState(() => _soundEnabled = val);
              sl<AudioService>().setSoundEnabled(val);
            },
          ),
          if (_soundEnabled)
            ListTile(
              title: const Text('Ambient Sound (Loop)'),
              subtitle: Text(isPremium ? 'Select sound' : 'Premium Only'),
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

          // --- Appearance ---
          const Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('True Black for OLED displays'),
            value: isDark,
            onChanged: (val) {
              context.read<ThemeCubit>().toggleTheme(val);
            },
          ),
          
          const Divider(height: 30),
          
          // --- Legal & About ---
           const Text('About', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
           ListTile(
             leading: const Icon(Icons.restore),
             title: const Text('Restore Purchases'),
             onTap: () async {
               final success = await sl<PurchaseManager>().restorePurchases();
               if (success && mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text('Purchases restored successfully')),
                 );
               }
             },
           ),
           ListTile(
             leading: const Icon(Icons.privacy_tip),
             title: const Text('Privacy Policy'),
             onTap: _launchPrivacyPolicy,
           ),
           ListTile(
             leading: const Icon(Icons.info),
             title: const Text('About App'),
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
           const SnackBar(content: Text('Could not launch privacy policy')),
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
        title: const Text('About FocusFlow'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: ${packageInfo.version}'),
            Text('Build Number: ${packageInfo.buildNumber}'),
            const SizedBox(height: 10),
            const Text('© 2024 Your Company Name'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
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
                label: '$value min',
                onChanged: isLocked ? null : onChanged, // Disabled if locked
              ),
            ),
            SizedBox(
              width: 50,
              child: Text('$value m', textAlign: TextAlign.end),
            ),
          ],
        ),
        if (isLocked)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
            child: GestureDetector(
              onTap: _showPaywall,
              child: const Text(
                'Upgrade to adjust duration',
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
        title: const Text('Choose Ambience'),
        children: [
          _ambientOption(ctx, 'None', null),
          _ambientOption(ctx, 'Rain', 'rain.mp3'),
          _ambientOption(ctx, 'Coffee Shop', 'coffee.mp3'),
          _ambientOption(ctx, 'White Noise', 'whitenoise.mp3'),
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
