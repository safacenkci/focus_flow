import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import '../../../../injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsBloc>()..add(SettingsStarted()),
      child: const SettingsPageView(),
    );
  }
}

class SettingsPageView extends StatelessWidget {
  const SettingsPageView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.settings.isDarkMode != current.settings.isDarkMode,
      listener: (context, state) {
        context.read<ThemeCubit>().toggleTheme(state.settings.isDarkMode);
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundDark,
        appBar: AppBar(
          title: Text(
            'Ayarlar',
            style: AppTheme.textTheme.headlineSmall,
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildGeneralSection(context),
              const Gap(24),
              _buildDangerZone(context),
              const Gap(24),
              _buildAboutSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralSection(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        return _SettingsSection(
          title: 'GENEL',
          children: [
            _SettingsTile(
              icon: Icons.dark_mode_rounded,
              title: 'Karanlık Mod',
              trailing: Switch.adaptive(
                value: state.settings.isDarkMode,
                activeTrackColor: AppTheme.softMint,
                onChanged: (value) {
                  context
                      .read<SettingsBloc>()
                      .add(SettingsDarkModeToggled(value));
                },
              ),
            ),
            _SettingsTile(
              icon: Icons.vibration_rounded,
              title: 'Titreşim',
              trailing: Switch.adaptive(
                value: state.settings.isVibrationEnabled,
                activeTrackColor: AppTheme.softMint,
                onChanged: (value) {
                  context
                      .read<SettingsBloc>()
                      .add(SettingsVibrationToggled(value));
                },
              ),
            ),
            _SettingsTile(
              icon: Icons.notifications_active_rounded,
              title: 'Bildirimler',
              trailing: Switch.adaptive(
                value: state.settings.areNotificationsEnabled,
                activeTrackColor: AppTheme.softMint,
                onChanged: (value) {
                  context
                      .read<SettingsBloc>()
                      .add(SettingsNotificationsToggled(value));
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return _SettingsSection(
      title: 'TEHLİKELİ BÖLGE',
      children: [
        _SettingsTile(
          icon: Icons.delete_forever_rounded,
          iconColor: AppTheme.error,
          title: 'Tüm Verileri Sıfırla',
          titleColor: AppTheme.error,
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          onTap: () => _showResetConfirmation(context),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _SettingsSection(
      title: 'HAKKINDA',
      children: [
        _SettingsTile(
          icon: Icons.info_outline_rounded,
          title: 'Versiyon',
          trailing: Text(
            '1.0.0',
            style: AppTheme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Emin misiniz?'),
        content: const Text(
          'Tüm istatistikleriniz, XP puanlarınız ve ayarlarınız kalıcı olarak silinecek. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsBloc>().add(SettingsResetData());
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tüm veriler başarıyla sıfırlandı.'),
                  backgroundColor: AppTheme.success,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            title,
            style: AppTheme.textTheme.labelMedium?.copyWith(
              color: AppTheme.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.textPrimary.withValues(alpha: 0.05),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  Divider(
                    height: 1,
                    indent: 56,
                    color: AppTheme.textPrimary.withValues(alpha: 0.05),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16), // Match section radius if single
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    (iconColor ?? AppTheme.textPrimary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppTheme.textPrimary,
                size: 20,
              ),
            ),
            const Gap(16),
            Expanded(
              child: Text(
                title,
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: titleColor,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
