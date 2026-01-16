import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:screen_brightness/screen_brightness.dart';
// import 'package:lottie/lottie.dart'; // Uncomment when adding confetti.json
import 'package:gap/gap.dart';
// import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
// Using alternative: heatmap_calendar or custom implementation
import '../../../../injection_container.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/gamification_service.dart';
import '../../../../core/services/timer_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/audio_service.dart';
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
  
  // Landscape gesture controls
  final ScreenBrightness _screenBrightness = ScreenBrightness();
  double _currentBrightness = 0.5;
  double _currentVolume = 0.5;
  bool _showBrightnessOverlay = false;
  bool _showVolumeOverlay = false;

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
    
    // Initialize brightness
    _initBrightness();
  }
  
  Future<void> _initBrightness() async {
    try {
      _currentBrightness = await _screenBrightness.current;
    } catch (e) {
      // Ignore, use default 0.5
      _currentBrightness = 0.5;
    }
    
    // Initialize volume from AudioService
    try {
      final audioService = sl<AudioService>();
      _currentVolume = audioService.volume;
    } catch (e) {
      _currentVolume = 0.5;
    }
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
    return BlocConsumer<TimerBloc, TimerState>(
      listener: (context, state) {
        if (state.status == TimerStatus.completed) {
          _showSuccessDialog(context, state.isWorkTime);
        }
      },
      builder: (context, state) {
        return OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            
            // Zen Mode: Hide system UI in landscape
            if (isLandscape) {
              SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
            } else {
              SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
            }
            
            return Scaffold(
              body: Stack(
                children: [
                  // Animated Background
                  _AnimatedBackground(controller: _backgroundController),
                  
                  // Main Content
                  SafeArea(
                    child: isLandscape
                        ? _buildZenMode(context, state)
                        : _buildPortraitMode(context, state),
                  ),
                  
                  // Success Animation Overlay
                  if (_showSuccessAnimation)
                    _SuccessAnimationOverlay(isWorkTime: state.isWorkTime),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Portrait Mode - No Scroll, Fit Screen
  Widget _buildPortraitMode(BuildContext context, TimerState state) {
    return Column(
      children: [
        // App Bar
        _buildAppBar(context),
        
        // Main Timer Section - Fits screen without scroll
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Calculate available space and scale elements
              final availableHeight = constraints.maxHeight;
              final isCompact = availableHeight < 600;
              
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Gamification Card - Flexible
                    Flexible(
                      flex: isCompact ? 1 : 2,
                      child: _buildGamificationCard(context, isCompact: isCompact),
                    ),
                    
                    const Gap(8),
                    
                    // Activity Heatmap - Flexible
                    Flexible(
                      flex: isCompact ? 1 : 2,
                      child: _buildHeatmapCard(context, isCompact: isCompact),
                    ),
                    
                    const Gap(8),
                    
                    // Work/Break Toggle
                    _buildTypeToggle(context, state),
                    
                    const Gap(12),
                    
                    // Breathing Timer with Tap-to-Toggle - Main focus
                    Flexible(
                      flex: isCompact ? 3 : 4,
                      child: Center(
                        child: BreathingTimer(
                          progress: state.progress.clamp(0.0, 1.0),
                          timeString: state.timerString,
                          statusText: _getStatusText(state.status),
                          isWorkTime: state.isWorkTime,
                          size: isCompact ? 200 : 280,
                          onTap: () {
                            _triggerHaptic();
                            if (state.status == TimerStatus.running) {
                              context.read<TimerBloc>().add(TimerPaused());
                            } else if (state.status == TimerStatus.paused ||
                                       state.status == TimerStatus.initial ||
                                       state.status == TimerStatus.completed) {
                              context.read<TimerBloc>().add(TimerStarted());
                            }
                          },
                        ),
                      ),
                    ),
                    
                    const Gap(12),
                    
                    // Minimal Reset Button
                    _buildMinimalResetButton(context),
                    
                    const Gap(8),
                    
                    // Session Count - Flexible
                    Flexible(
                      flex: 1,
                      child: _buildSessionCount(state, isCompact: isCompact),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Landscape Mode - Zen Mode with Netflix-style Gestures
  Widget _buildZenMode(BuildContext context, TimerState state) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final gestureZoneWidth = screenWidth * 0.2; // 20% of screen width for gesture zones
    
    return Stack(
      children: [
        // Huge Timer Text (Zen Mode) - Centered
        Center(
          child: BreathingTimer(
            progress: state.progress.clamp(0.0, 1.0),
            timeString: state.timerString,
            statusText: _getStatusText(state.status),
            isWorkTime: state.isWorkTime,
            size: screenHeight * 0.6, // Scale up for landscape
            onTap: () {
              _triggerHaptic();
              if (state.status == TimerStatus.running) {
                context.read<TimerBloc>().add(TimerPaused());
              } else if (state.status == TimerStatus.paused ||
                         state.status == TimerStatus.initial ||
                         state.status == TimerStatus.completed) {
                context.read<TimerBloc>().add(TimerStarted());
              }
            },
          ),
        ),
        
        // Left Gesture Zone - Brightness Control
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: gestureZoneWidth,
          child: GestureDetector(
            onVerticalDragStart: (_) {
              setState(() {
                _showBrightnessOverlay = true;
              });
            },
            onVerticalDragUpdate: (details) async {
              final delta = -details.delta.dy / screenHeight; // Invert: drag up = brighter
              _currentBrightness = (_currentBrightness + delta).clamp(0.0, 1.0);
              
              try {
                await _screenBrightness.setScreenBrightness(_currentBrightness);
              } catch (e) {
                // Ignore
              }
              
              setState(() {});
            },
            onVerticalDragEnd: (_) {
              // Hide overlay after delay
              Future.delayed(const Duration(milliseconds: 2000), () {
                if (mounted) {
                  setState(() {
                    _showBrightnessOverlay = false;
                  });
                }
              });
            },
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
        
        // Right Gesture Zone - Volume Control
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: gestureZoneWidth,
          child: GestureDetector(
            onVerticalDragStart: (_) {
              setState(() {
                _showVolumeOverlay = true;
              });
            },
            onVerticalDragUpdate: (details) async {
              final delta = -details.delta.dy / screenHeight; // Invert: drag up = louder
              _currentVolume = (_currentVolume + delta).clamp(0.0, 1.0);
              
              final audioService = sl<AudioService>();
              await audioService.setVolume(_currentVolume);
              
              setState(() {});
            },
            onVerticalDragEnd: (_) {
              // Hide overlay after delay
              Future.delayed(const Duration(milliseconds: 2000), () {
                if (mounted) {
                  setState(() {
                    _showVolumeOverlay = false;
                  });
                }
              });
            },
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
        
        // Brightness Overlay (Always in Stack, visibility controlled)
        if (_showBrightnessOverlay)
          _buildBrightnessOverlay(),
        
        // Volume Overlay (Always in Stack, visibility controlled)
        if (_showVolumeOverlay)
          _buildVolumeOverlay(),
      ],
    );
  }
  
  // Brightness Overlay (Left side)
  Widget _buildBrightnessOverlay() {
    return Positioned(
      left: 24,
      top: 0,
      bottom: 0,
      child: Center(
        child: AnimatedOpacity(
          opacity: _showBrightnessOverlay ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _currentBrightness > 0.5 
                      ? Icons.brightness_high_rounded 
                      : Icons.brightness_low_rounded,
                  color: Colors.white,
                  size: 36,
                ),
                const SizedBox(height: 16),
                Container(
                  width: 6,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 140 * _currentBrightness,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${(_currentBrightness * 100).toInt()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  // Volume Overlay (Right side)
  Widget _buildVolumeOverlay() {
    return Positioned(
      right: 24,
      top: 0,
      bottom: 0,
      child: Center(
        child: AnimatedOpacity(
          opacity: _showVolumeOverlay ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _currentVolume > 0.5 
                      ? Icons.volume_up_rounded 
                      : _currentVolume > 0.0
                          ? Icons.volume_down_rounded
                          : Icons.volume_off_rounded,
                  color: Colors.white,
                  size: 36,
                ),
                const SizedBox(height: 16),
                Container(
                  width: 6,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 140 * _currentVolume,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${(_currentVolume * 100).toInt()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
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

  // Minimal Reset Button (only button remaining)
  Widget _buildMinimalResetButton(BuildContext context, {bool isTiny = false}) {
    return Opacity(
      opacity: 0.5, // Subtle, doesn't compete for attention
      child: TextButton(
        onPressed: () {
          _triggerHaptic();
          context.read<TimerBloc>().add(TimerReset());
        },
        style: TextButton.styleFrom(
          padding: isTiny 
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.refresh_rounded,
              size: isTiny ? 16 : 20,
              color: AppTheme.textSecondary,
            ),
            if (!isTiny) ...[
              const Gap(6),
              Text(
                'Sıfırla',
                style: AppTheme.textTheme.labelMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate()
      .fadeIn(duration: 400.ms, delay: 300.ms);
  }

  Widget _buildSessionCount(TimerState state, {bool isCompact = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 16,
        vertical: isCompact ? 6 : 8,
      ),
      decoration: AppTheme.glassmorphismDecoration,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: AppTheme.neonMint,
            size: isCompact ? 16 : 18,
          ),
          const Gap(6),
          Text(
            '${state.sessionCount} Oturum',
            style: AppTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              fontSize: isCompact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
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

  Widget _buildGamificationCard(BuildContext context, {bool isCompact = false}) {
    final gamificationService = sl<GamificationService>();
    final level = gamificationService.currentLevel;
    final xp = gamificationService.currentXP;
    final progress = gamificationService.levelProgress;
    final title = gamificationService.levelTitle;
    final streak = gamificationService.currentStreak;

    return Container(
      padding: EdgeInsets.all(isCompact ? 8 : 12),
      decoration: AppTheme.glassmorphismDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seviye $level - $title',
                      style: AppTheme.textTheme.titleSmall?.copyWith(
                        color: AppTheme.neonMint,
                        fontSize: isCompact ? 12 : 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Gap(2),
                    Text(
                      '$xp XP • 🔥 $streak gün',
                      style: AppTheme.textTheme.bodySmall?.copyWith(
                        fontSize: isCompact ? 10 : 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(isCompact ? 6 : 8),
                decoration: BoxDecoration(
                  color: AppTheme.neonMint.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Lv.$level',
                  style: AppTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.neonMint,
                    fontSize: isCompact ? 14 : 18,
                  ),
                ),
              ),
            ],
          ),
          if (!isCompact) ...[
            const Gap(8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppTheme.surface,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonMint),
              ),
            ),
            const Gap(2),
            Text(
              'Seviye ${level + 1} için %${(progress * 100).toInt()}',
              style: AppTheme.textTheme.bodySmall?.copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeatmapCard(BuildContext context, {bool isCompact = false}) {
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
      padding: EdgeInsets.all(isCompact ? 8 : 12),
      decoration: AppTheme.glassmorphismDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aktivite',
                style: AppTheme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: isCompact ? 12 : 14,
                ),
              ),
              if (!purchaseManager.isPremium)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.electricPurple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '7 Gün',
                    style: AppTheme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.electricPurple,
                      fontSize: isCompact ? 8 : 10,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.neonMint.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Tam Yıl',
                    style: AppTheme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.neonMint,
                      fontSize: isCompact ? 8 : 10,
                    ),
                  ),
                ),
            ],
          ),
          if (!isCompact) ...[
            const Gap(8),
            if (heatmapData.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Henüz aktivite yok',
                    style: AppTheme.textTheme.bodySmall?.copyWith(fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              _buildCustomHeatmap(heatmapData, isCompact: isCompact),
            if (!purchaseManager.isPremium)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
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
                    'Premium\'a Yükselt',
                    style: AppTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.electricPurple,
                      decoration: TextDecoration.underline,
                      fontSize: 9,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomHeatmap(Map<DateTime, int> heatmapData, {bool isCompact = false}) {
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
      
      final boxSize = isCompact ? 24.0 : 28.0;
      dayWidgets.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: boxSize,
              height: boxSize,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            if (!isCompact) ...[
              const SizedBox(height: 3),
              Text(
                _getDayAbbreviation(date.weekday),
                style: AppTheme.textTheme.labelSmall?.copyWith(fontSize: 9),
              ),
            ],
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
