import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
// import 'package:lottie/lottie.dart'; // Uncomment when adding confetti.json
import 'package:gap/gap.dart';
// import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
// Using alternative: heatmap_calendar or custom implementation
import '../../../../injection_container.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/gamification_service.dart';
import '../../../../core/services/timer_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/timer_bloc.dart';
import '../widgets/breathing_timer.dart';
import '../../../premium/presentation/widgets/paywall_widget.dart';
import '../../../premium/data/purchase_manager.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../stats/presentation/pages/stats_page.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TimerBloc>(),
      child: const TimerPageView(),
    );
  }
}

class TimerPageView extends StatefulWidget {
  const TimerPageView({Key? key}) : super(key: key);

  @override
  State<TimerPageView> createState() => _TimerPageViewState();
}

class _TimerPageViewState extends State<TimerPageView> 
    with WidgetsBindingObserver, TickerProviderStateMixin {
  bool _showSuccessAnimation = false;
  late AnimationController _backgroundController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    sl<NotificationService>().requestPermissions();
    
    // Background animation controller
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<TimerBloc>().add(TimerResumedApp());
    } else if (state == AppLifecycleState.inactive || 
               state == AppLifecycleState.paused) {
      // Phase 5: Handle PiP for Premium users
      final purchaseManager = sl<PurchaseManager>();
      final timerService = sl<TimerService>();
      if (purchaseManager.isPremium) {
        timerService.enterPictureInPicture();
      }
    }
  }

  void _checkPremiumAndShowStats(BuildContext context) {
    if (sl<PurchaseManager>().isPremium) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StatsPage()),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const PaywallWidget(),
      );
    }
  }

  void _triggerHaptic() {
    HapticFeedback.mediumImpact();
  }

  void _showSuccessDialog(BuildContext context, bool isWorkTime) {
    setState(() {
      _showSuccessAnimation = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showSuccessAnimation = false;
        });
        _showCompletionDialog(context, isWorkTime);
      }
    });
  }

  void _showCompletionDialog(BuildContext context, bool isWorkTime) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => _CompletionDialog(isWorkTime: isWorkTime),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TimerBloc, TimerState>(
        listener: (context, state) {
          if (state.status == TimerStatus.completed) {
            _showSuccessDialog(context, state.isWorkTime);
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              // Animated Background
              _AnimatedBackground(controller: _backgroundController),
              
              // Main Content
              SafeArea(
                child: Column(
                  children: [
                    // App Bar
                    _buildAppBar(context),
                    
                    // Main Timer Section
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Gamification Card
                              _buildGamificationCard(context),
                              
                              const Gap(20),
                              
                              // Activity Heatmap
                              _buildHeatmapCard(context),
                              
                              const Gap(20),
                              
                              // Work/Break Toggle
                              _buildTypeToggle(context, state),
                              
                              const Gap(40),
                              
                              // Breathing Timer
                              BreathingTimer(
                                progress: state.progress.clamp(0.0, 1.0),
                                timeString: state.timerString,
                                statusText: _getStatusText(state.status),
                                isWorkTime: state.isWorkTime,
                              ),
                              
                              const Gap(60),
                              
                              // Control Buttons
                              _buildControls(context, state),
                              
                              const Gap(30),
                              
                              // Session Count
                              _buildSessionCount(state),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Success Animation Overlay
              if (_showSuccessAnimation)
                _SuccessAnimationOverlay(isWorkTime: state.isWorkTime),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'FocusFlow',
            style: AppTheme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.neonMint,
              fontWeight: FontWeight.w700,
            ),
          ).animate()
            .fadeIn(duration: 400.ms)
            .slideX(begin: -0.2, duration: 400.ms),
          
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.bar_chart_rounded),
                onPressed: () {
                  _triggerHaptic();
                  _checkPremiumAndShowStats(context);
                },
                tooltip: 'İstatistikler',
              ).animate(delay: 100.ms)
                .fadeIn(duration: 400.ms)
                .scale(begin: const Offset(0.8, 0.8)),
              
              IconButton(
                icon: const Icon(Icons.settings_rounded),
                onPressed: () {
                  _triggerHaptic();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
              ).animate(delay: 200.ms)
                .fadeIn(duration: 400.ms)
                .scale(begin: const Offset(0.8, 0.8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeToggle(BuildContext context, TimerState state) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.textPrimary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            context: context,
            label: 'Çalışma',
            isSelected: state.isWorkTime,
            color: AppTheme.workColor,
            onTap: state.status != TimerStatus.running
                ? () {
                    _triggerHaptic();
                    context.read<TimerBloc>().add(const TimerTypeChanged(true));
                  }
                : null,
          ),
          _buildToggleButton(
            context: context,
            label: 'Mola',
            isSelected: !state.isWorkTime,
            color: AppTheme.breakColor,
            onTap: state.status != TimerStatus.running
                ? () {
                    _triggerHaptic();
                    context.read<TimerBloc>().add(const TimerTypeChanged(false));
                  }
                : null,
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 500.ms)
      .slideY(begin: -0.2, duration: 500.ms);
  }

  Widget _buildToggleButton({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: color, width: 2)
              : null,
        ),
        child: Text(
          label,
          style: AppTheme.textTheme.labelLarge?.copyWith(
            color: isSelected ? color : AppTheme.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, TimerState state) {
    if (state.status == TimerStatus.initial || 
        state.status == TimerStatus.completed) {
      return _buildStartButton(context);
    } else {
      return _buildPauseResumeButtons(context, state);
    }
  }

  Widget _buildStartButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.neonMintGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.neonMintGlow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _triggerHaptic();
            context.read<TimerBloc>().add(TimerStarted());
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_arrow_rounded, size: 28),
                const Gap(12),
                Text(
                  'BAŞLAT',
                  style: AppTheme.textTheme.titleLarge?.copyWith(
                    color: AppTheme.backgroundDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate()
      .fadeIn(duration: 600.ms, delay: 200.ms)
      .scale(begin: const Offset(0.9, 0.9), duration: 600.ms, delay: 200.ms);
  }

  Widget _buildPauseResumeButtons(BuildContext context, TimerState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Pause/Resume Button
        Container(
          decoration: BoxDecoration(
            gradient: state.status == TimerStatus.running
                ? AppTheme.neonMintGradient
                : AppTheme.electricPurpleGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: state.status == TimerStatus.running
                ? AppTheme.neonMintGlow
                : AppTheme.electricPurpleGlow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _triggerHaptic();
                if (state.status == TimerStatus.running) {
                  context.read<TimerBloc>().add(TimerPaused());
                } else {
                  context.read<TimerBloc>().add(TimerStarted());
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.status == TimerStatus.running
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 24,
                      color: AppTheme.backgroundDark,
                    ),
                    const Gap(10),
                    Text(
                      state.status == TimerStatus.running ? 'DURAKLAT' : 'DEVAM ET',
                      style: AppTheme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.backgroundDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        const Gap(16),
        
        // Reset Button
        Container(
          decoration: AppTheme.glassmorphismDecoration,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _triggerHaptic();
                context.read<TimerBloc>().add(TimerReset());
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                child: Text(
                  'SIFIRLA',
                  style: AppTheme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ).animate()
      .fadeIn(duration: 500.ms)
      .slideY(begin: 0.2, duration: 500.ms);
  }

  Widget _buildSessionCount(TimerState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: AppTheme.glassmorphismDecoration,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: AppTheme.neonMint,
            size: 20,
          ),
          const Gap(8),
          Text(
            '${state.sessionCount} Oturum',
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 600.ms, delay: 400.ms)
      .slideY(begin: 0.2, duration: 600.ms, delay: 400.ms);
  }

  String _getStatusText(TimerStatus status) {
    switch (status) {
      case TimerStatus.running:
        return 'ODAKLAN';
      case TimerStatus.paused:
        return 'DURAKLATILDI';
      case TimerStatus.completed:
        return 'TAMAMLANDI';
      default:
        return 'HAZIR';
    }
  }

  Widget _buildGamificationCard(BuildContext context) {
    final gamificationService = sl<GamificationService>();
    final level = gamificationService.currentLevel;
    final xp = gamificationService.currentXP;
    final progress = gamificationService.levelProgress;
    final title = gamificationService.levelTitle;
    final streak = gamificationService.currentStreak;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassmorphismDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seviye $level - $title',
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.neonMint,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    '$xp XP • 🔥 $streak gün serisi',
                    style: AppTheme.textTheme.bodySmall,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.neonMint.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Lv.$level',
                  style: AppTheme.textTheme.titleLarge?.copyWith(
                    color: AppTheme.neonMint,
                  ),
                ),
              ),
            ],
          ),
          const Gap(12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.surface,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonMint),
            ),
          ),
          const Gap(4),
          Text(
            'Seviye ${level + 1} için %${(progress * 100).toInt()}',
            style: AppTheme.textTheme.bodySmall,
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 500.ms, delay: 100.ms)
      .slideY(begin: -0.2, duration: 500.ms, delay: 100.ms);
  }

  Widget _buildHeatmapCard(BuildContext context) {
    final storageService = sl<StorageService>();
    final purchaseManager = sl<PurchaseManager>();
    final timestamps = storageService.getSessionTimestamps();
    
    // Filter based on premium status
    final now = DateTime.now();
    final cutoffDate = purchaseManager.isPremium
        ? now.subtract(const Duration(days: 365)) // Full year for premium
        : now.subtract(const Duration(days: 7)); // Last 7 days for free

    final filteredTimestamps = timestamps.where((t) => t.isAfter(cutoffDate)).toList();
    
    // Convert to heatmap format
    final Map<DateTime, int> heatmapData = {};
    for (final timestamp in filteredTimestamps) {
      final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
      heatmapData[date] = (heatmapData[date] ?? 0) + 1;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassmorphismDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aktivite Haritası',
                style: AppTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimary,
                ),
              ),
              if (!purchaseManager.isPremium)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.electricPurple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '7 Gün',
                    style: AppTheme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.electricPurple,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.neonMint.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Tam Yıl',
                    style: AppTheme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.neonMint,
                    ),
                  ),
                ),
            ],
          ),
          const Gap(12),
          if (heatmapData.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Henüz aktivite yok. Oturumları tamamlayarak haritanızı görün!',
                  style: AppTheme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            _buildCustomHeatmap(heatmapData),
          if (!purchaseManager.isPremium)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: GestureDetector(
                onTap: () {
                  _triggerHaptic();
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const PaywallWidget(),
                  );
                },
                child: Text(
                  'Tam Yıl Haritası için Premium\'a Yükselt',
                  style: AppTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.electricPurple,
                    decoration: TextDecoration.underline,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 500.ms, delay: 200.ms)
      .slideY(begin: -0.2, duration: 500.ms, delay: 200.ms);
  }

  Widget _buildCustomHeatmap(Map<DateTime, int> heatmapData) {
    // Simple custom heatmap implementation
    // TODO: Replace with flutter_heatmap_calendar after running flutter pub get
    final now = DateTime.now();
    final daysToShow = 7; // Show last 7 days
    final List<Widget> dayWidgets = [];
    
    for (int i = daysToShow - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final count = heatmapData[date] ?? 0;
      
      Color color;
      if (count == 0) {
        color = AppTheme.surface.withOpacity(0.3);
      } else if (count == 1) {
        color = AppTheme.surfaceLight;
      } else if (count == 2) {
        color = AppTheme.electricPurple.withOpacity(0.5);
      } else if (count == 3) {
        color = AppTheme.electricPurple;
      } else {
        color = AppTheme.neonMint;
      }
      
      dayWidgets.add(
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getDayAbbreviation(date.weekday),
              style: AppTheme.textTheme.labelSmall,
            ),
          ],
        ),
      );
    }
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: dayWidgets,
    );
  }

  String _getDayAbbreviation(int weekday) {
    const days = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P']; // Pazartesi, Salı, Çarşamba, Perşembe, Cuma, Cumartesi, Pazar
    return days[weekday - 1];
  }
}

// Animated Background
class _AnimatedBackground extends StatelessWidget {
  final AnimationController controller;

  const _AnimatedBackground({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final angle = controller.value * 2 * 3.14159;
        return Container(
          decoration: BoxDecoration(
            gradient: SweepGradient(
              center: Alignment.center,
              startAngle: angle,
              colors: [
                AppTheme.backgroundDark,
                AppTheme.backgroundDarker,
                AppTheme.backgroundDark,
                AppTheme.backgroundDarker,
                AppTheme.backgroundDark,
              ],
              stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// Success Animation Overlay
class _SuccessAnimationOverlay extends StatelessWidget {
  final bool isWorkTime;

  const _SuccessAnimationOverlay({required this.isWorkTime});

  @override
  Widget build(BuildContext context) {
    // Note: Add a confetti.json Lottie file to assets/animations/
    // For now, using a simple celebration animation
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.celebration_rounded,
              size: 120,
              color: isWorkTime ? AppTheme.workColor : AppTheme.breakColor,
            ),
            // Uncomment when you add confetti.json:
            // Lottie.asset(
            //   'assets/animations/confetti.json',
            //   repeat: false,
            //   fit: BoxFit.cover,
            // ),
          ],
        ),
      ),
    ).animate()
      .fadeIn(duration: 300.ms)
      .scale(begin: const Offset(0.5, 0.5), duration: 400.ms)
      .then()
      .fadeOut(duration: 500.ms, delay: 1500.ms);
  }
}

// Completion Dialog with Glassmorphism
class _CompletionDialog extends StatelessWidget {
  final bool isWorkTime;

  const _CompletionDialog({required this.isWorkTime});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: AppTheme.glassmorphismDecoration.copyWith(
              color: AppTheme.surface.withOpacity(0.9),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.celebration_rounded,
                  size: 64,
                  color: isWorkTime ? AppTheme.workColor : AppTheme.breakColor,
                ),
                const Gap(20),
                Text(
                  isWorkTime ? 'Çalışma Oturumu Tamamlandı!' : 'Mola Bitti!',
                  style: AppTheme.textTheme.headlineSmall?.copyWith(
                    color: isWorkTime ? AppTheme.workColor : AppTheme.breakColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Gap(12),
                Text(
                  isWorkTime
                      ? 'Harika iş! Hak ettiğin bir mola zamanı.'
                      : 'Tekrar çalışmaya hazır mısın?',
                  style: AppTheme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const Gap(24),
                Container(
                  decoration: BoxDecoration(
                    gradient: isWorkTime
                        ? AppTheme.neonMintGradient
                        : AppTheme.electricPurpleGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        child: Text(
                          'Devam Et',
                          style: AppTheme.textTheme.titleMedium?.copyWith(
                            color: AppTheme.backgroundDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate()
      .fadeIn(duration: 400.ms)
      .scale(begin: const Offset(0.8, 0.8), duration: 400.ms);
  }
}
