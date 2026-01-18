import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import 'package:flutter/services.dart';

import '../../../../core/theme/gen_z_theme.dart';
import '../bloc/timer_bloc.dart';

class GenZTimer extends StatefulWidget {
  const GenZTimer({Key? key}) : super(key: key);

  @override
  State<GenZTimer> createState() => _GenZTimerState();
}

class _GenZTimerState extends State<GenZTimer> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GenZTheme.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: DotPatternPainter(),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const Spacer(),
                  _buildTimerStage(),
                  const Spacer(),
                  _buildControls(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: _buildMascot(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.rotate(
          angle: -5 * math.pi / 180,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: GenZTheme.hotPink,
              border: Border.all(color: GenZTheme.inkBlack, width: 3),
              boxShadow: GenZTheme.hardShadow,
            ),
            child: Row(
              children: [
                Text(
                  'STREAK',
                  style: GenZTheme.bungeeFont.copyWith(
                    color: GenZTheme.inkBlack,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '🔥 07',
                  style: GenZTheme.bungeeFont.copyWith(
                    color: GenZTheme.inkBlack,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
        Transform.rotate(
          angle: 2 * math.pi / 180,
          child: Container(
            width: 180,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: GenZTheme.paperWhite,
              border: Border.all(color: GenZTheme.inkBlack, width: 3),
              boxShadow: GenZTheme.hardShadow,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LVL 12',
                      style: GenZTheme.vt323Font.copyWith(
                        color: GenZTheme.inkBlack,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '1450 XP',
                      style: GenZTheme.vt323Font.copyWith(
                        color: GenZTheme.inkBlack,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDDDDD),
                    border: Border.all(color: GenZTheme.inkBlack, width: 2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.65,
                    child: Container(
                      color: GenZTheme.acidGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimerStage() {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        double progress = state.progress;

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -50,
              left: -30,
              child: Transform.rotate(
                angle: -15 * math.pi / 180,
                child: _buildSticker(
                    'NO PHONES! 🚫', GenZTheme.sunnyYellow, GenZTheme.inkBlack),
              ),
            ),
            Positioned(
              bottom: -50,
              right: -20,
              child: Transform.rotate(
                angle: 10 * math.pi / 180,
                child: _buildSticker(
                    'GET IT DONE! ✨', GenZTheme.hotPink, Colors.white),
              ),
            ),
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: GenZTheme.acidGreen,
                borderRadius: BorderRadius.circular(60),
                border: Border.all(color: GenZTheme.inkBlack, width: 8),
                boxShadow: const [
                  BoxShadow(
                    color: GenZTheme.inkBlack,
                    offset: Offset(12, 12),
                    blurRadius: 0,
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(52),
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 300 * progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: const BoxDecoration(
                            color: GenZTheme.hotPink,
                            border: Border(
                                top: BorderSide(
                                    color: GenZTheme.inkBlack, width: 6))),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            state.timerString,
                            style: GenZTheme.bungeeFont.copyWith(
                              fontSize: 72,
                              color: GenZTheme.inkBlack,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            color: GenZTheme.inkBlack,
                            child: Text(
                              state.status == TimerStatus.running
                                  ? 'RUNNING'
                                  : 'DEEP WORK MODE',
                              style: GenZTheme.vt323Font.copyWith(
                                color: GenZTheme.acidGreen,
                                fontSize: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              child: Transform.rotate(
                angle: -2 * math.pi / 180,
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFF9C4),
                      border: Border.all(color: const Color(0xFFDDDDDD)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          offset: const Offset(5, 5),
                          blurRadius: 15,
                        )
                      ]),
                  child: Column(
                    children: [
                      const Text('📌', style: TextStyle(fontSize: 20)),
                      const SizedBox(height: 5),
                      Text(
                        '"Don\'t stop now, future you will be so hyped."',
                        style: GenZTheme.permanentMarkerFont.copyWith(
                          color: const Color(0xFF333333),
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSticker(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: GenZTheme.inkBlack, width: 2),
        boxShadow: const [
          BoxShadow(
            color: GenZTheme.inkBlack,
            offset: Offset(4, 4),
            blurRadius: 0,
          )
        ],
      ),
      child: Text(
        text,
        style: GenZTheme.permanentMarkerFont.copyWith(
          color: textCol,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildControls() {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        return Row(
          children: [
            Expanded(
              child: _buildBrutalistButton(
                label: state.status == TimerStatus.running
                    ? 'PAUSE'
                    : 'START FOCUS',
                color: GenZTheme.acidGreen,
                textColor: GenZTheme.inkBlack,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  if (state.status == TimerStatus.running) {
                    context.read<TimerBloc>().add(TimerPaused());
                  } else {
                    context.read<TimerBloc>().add(TimerStarted());
                  }
                },
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildBrutalistButton(
                label: 'TAKE BREAK',
                color: GenZTheme.electricPurple,
                textColor: GenZTheme.paperWhite,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  context.read<TimerBloc>().add(const TimerTypeChanged(false));
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBrutalistButton({
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTapDown: (_) => HapticFeedback.selectionClick(),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: GenZTheme.inkBlack, width: 4),
          boxShadow: const [
            BoxShadow(
              color: GenZTheme.inkBlack,
              offset: Offset(6, 6),
              blurRadius: 0,
            )
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GenZTheme.bungeeFont.copyWith(
              color: textColor,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMascot() {
    return _BouncingMascot();
  }
}

class _BouncingMascot extends StatefulWidget {
  @override
  _BouncingMascotState createState() => _BouncingMascotState();
}

class _BouncingMascotState extends State<_BouncingMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double t = _controller.value;
        double y = 0;
        double rot = 0;

        if (t < 0.5) {
          double localT = t * 2;
          y = -20.0 * localT;
          rot = 15.0 * localT * (math.pi / 180);
        } else {
          double localT = (t - 0.5) * 2;
          y = -20.0 * (1 - localT);
          rot = 15.0 * (1 - localT) * (math.pi / 180);
        }

        return Transform.translate(
          offset: Offset(0, y),
          child: Transform.rotate(
            angle: rot,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: GenZTheme.paperWhite,
                border: Border.all(color: GenZTheme.inkBlack, width: 3),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('⚡', style: TextStyle(fontSize: 32)),
              ),
            ),
          ),
        );
      },
    );
  }
}

class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    const double spacing = 24.0;
    const double radius = 1.0;

    for (double x = 2; x < size.width; x += spacing) {
      for (double y = 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
