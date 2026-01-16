import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

/// A "breathing" timer widget with glow effects and gradient text
class BreathingTimer extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  final String timeString;
  final String statusText;
  final bool isWorkTime;
  final double size;

  const BreathingTimer({
    Key? key,
    required this.progress,
    required this.timeString,
    required this.statusText,
    required this.isWorkTime,
    this.size = 280.0,
  }) : super(key: key);

  @override
  State<BreathingTimer> createState() => _BreathingTimerState();
}

class _BreathingTimerState extends State<BreathingTimer>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    
    // Breathing animation (slow, continuous)
    _breathingController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    // Pulse animation (faster, for active timer)
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.isWorkTime 
        ? AppTheme.workColor 
        : AppTheme.breakColor;
    final glow = widget.isWorkTime 
        ? AppTheme.neonMintGlow 
        : AppTheme.electricPurpleGlow;
    
    return AnimatedBuilder(
      animation: Listenable.merge([_breathingController, _pulseController]),
      builder: (context, child) {
        // Breathing scale (subtle, always active)
        final breathingScale = 1.0 + (_breathingController.value * 0.02);
        
        // Pulse scale (more pronounced when timer is running)
        final pulseScale = widget.progress > 0 && widget.progress < 1.0
            ? 1.0 + (math.sin(_pulseController.value * 2 * math.pi) * 0.03)
            : 1.0;
        
        final totalScale = breathingScale * pulseScale;
        
        return Transform.scale(
          scale: totalScale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: glow,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer glow ring
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _TimerPainter(
                    progress: widget.progress,
                    color: accentColor,
                    strokeWidth: 12,
                    glow: true,
                  ),
                ),
                // Main progress ring
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _TimerPainter(
                    progress: widget.progress,
                    color: accentColor,
                    strokeWidth: 10,
                    glow: false,
                  ),
                ),
                // Center content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Timer text with gradient
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [
                          accentColor,
                          accentColor.withOpacity(0.7),
                        ],
                      ).createShader(bounds),
                      child: Text(
                        widget.timeString,
                        style: AppTheme.textTheme.displayLarge?.copyWith(
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Status text
                    Text(
                      widget.statusText,
                      style: AppTheme.textTheme.labelLarge?.copyWith(
                        color: accentColor,
                        letterSpacing: 2,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ).animate()
      .fadeIn(duration: 600.ms, curve: Curves.easeOut)
      .scale(begin: const Offset(0.8, 0.8), duration: 600.ms, curve: Curves.easeOut);
  }
}

/// Custom painter for the timer ring with glow effect
class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;
  final bool glow;

  _TimerPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Background circle
    final backgroundPaint = Paint()
      ..color = AppTheme.surface.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    
    canvas.drawCircle(center, radius, backgroundPaint);
    
    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      
      if (glow) {
        // Add glow effect
        progressPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        progressPaint.color = color.withOpacity(0.6);
      }
      
      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2, // Start from top
        sweepAngle,
        false,
        progressPaint,
      );
      
      // Main progress line (without blur for sharpness)
      if (glow) {
        final sharpPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 0.7
          ..strokeCap = StrokeCap.round;
        
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          -math.pi / 2,
          sweepAngle,
          false,
          sharpPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TimerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.glow != glow;
  }
}
