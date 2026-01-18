import 'package:flutter/material.dart';
import '../../../../core/theme/gen_z_theme.dart';
import '../../../timer/presentation/pages/timer_page.dart';
import 'dart:math' as math;

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _scribbleController;

  @override
  void initState() {
    super.initState();
    _scribbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..repeat(reverse: true);

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const TimerPage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              const begin = Offset(0.0, 1.0);
              const end = Offset.zero;
              const curve = Curves.easeOutExpo;

              var tween =
                  Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _scribbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // This background Color MUST match the native splash color in pubspec.yaml
    return Scaffold(
      backgroundColor: GenZTheme.electricPurple,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _scribbleController,
                  builder: (context, child) {
                    double t = _scribbleController.value;
                    double angle = -3.0 * (math.pi / 180);
                    double dx = 0;
                    double dy = 0;

                    if (t < 0.5) {
                      double localT = t * 2;
                      angle = (-3.0 + (0.5 * localT)) * (math.pi / 180);
                      dx = 2 * localT;
                      dy = -1 * localT;
                    } else {
                      double localT = (t - 0.5) * 2;
                      angle = (-2.5 - (0.7 * localT)) * (math.pi / 180);
                      dx = 2 - (3 * localT);
                      dy = -1 + (2 * localT);
                    }

                    return Transform.translate(
                      offset: Offset(dx, dy),
                      child: Transform.rotate(
                        angle: angle,
                        child: Text(
                          'Focus Flow',
                          style: GenZTheme.bungeeFont.copyWith(
                            fontSize: 50,
                            color: GenZTheme.acidGreen,
                            letterSpacing: -2,
                            shadows: [
                              Shadow(
                                color: GenZTheme.inkBlack,
                                offset: const Offset(8, 8),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  color: GenZTheme.acidGreen,
                  child: Text(
                    'BOOTING VIBE_ENGINE.EXE...',
                    style: GenZTheme.vt323Font.copyWith(
                      color: GenZTheme.inkBlack,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
