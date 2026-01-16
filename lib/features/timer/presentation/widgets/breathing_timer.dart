import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

/// Static, distraction-free timer widget with elegant circular progress
class BreathingTimer extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String timeString;
  final String statusText;
  final bool isWorkTime;
  final double size;
  final VoidCallback? onTap; // Tap-to-toggle callback

  const BreathingTimer({
    Key? key,
    required this.progress,
    required this.timeString,
    required this.statusText,
    required this.isWorkTime,
    this.size = 280.0,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final accentColor = isWorkTime 
        ? AppTheme.workColor 
        : AppTheme.breakColor;
    
    Widget timerContent = Container(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Static, thin progress ring (no glow, no animation)
          CustomPaint(
            size: Size(size, size),
            painter: _StaticTimerPainter(
              progress: progress,
              color: accentColor,
              strokeWidth: 3.0, // Thin, elegant
            ),
          ),
          // Center content - Focus on numbers
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Timer text - Large and clear
              Text(
                timeString,
                style: AppTheme.textTheme.displayLarge?.copyWith(
                  fontSize: size * 0.2, // Responsive to size
                  fontWeight: FontWeight.w300, // Light, elegant
                  color: AppTheme.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              // Status text - Minimal
              Text(
                statusText,
                style: AppTheme.textTheme.labelMedium?.copyWith(
                  color: accentColor.withOpacity(0.7),
                  letterSpacing: 1,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    
    // Wrap with GestureDetector if onTap is provided
    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: timerContent,
      );
    }
    
    return timerContent;
  }
}

/// Static painter for the timer ring - No glow, no animation
class _StaticTimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _StaticTimerPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Background circle - Subtle
    final backgroundPaint = Paint()
      ..color = AppTheme.surface.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    
    canvas.drawCircle(center, radius, backgroundPaint);
    
    // Progress arc - Clean, matte
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color.withOpacity(0.8) // Matte, not bright
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      
      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2, // Start from top
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_StaticTimerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
