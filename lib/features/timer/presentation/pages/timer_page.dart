import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../../injection_container.dart';
import '../../../../core/services/notification_service.dart';
import '../bloc/timer_bloc.dart';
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

class _TimerPageViewState extends State<TimerPageView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Request permissions on start
    sl<NotificationService>().requestPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Context here is below BlocProvider, so it works.
      context.read<TimerBloc>().add(TimerResumedApp());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusFlow'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistics',
            onPressed: () => _checkPremiumAndShowStats(context),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<TimerBloc, TimerState>(
        listener: (context, state) {
          if (state.status == TimerStatus.completed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.isWorkTime 
                  ? 'Work Session Completed! Take a break.' 
                  : 'Break Over! Back to work.'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Timer Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('Work'),
                      selected: state.isWorkTime,
                      onSelected: (val) {
                         if (val && state.status != TimerStatus.running) {
                           context.read<TimerBloc>().add(const TimerTypeChanged(true));
                         }
                      },
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Break'),
                      selected: !state.isWorkTime,
                      onSelected: (val) {
                         if (val && state.status != TimerStatus.running) {
                           context.read<TimerBloc>().add(const TimerTypeChanged(false));
                         }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 50),
                
                // Circular Timer
                CircularPercentIndicator(
                  radius: 140.0,
                  lineWidth: 18.0,
                  percent: state.progress > 1.0 ? 1.0 : (state.progress < 0 ? 0 : state.progress),
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        state.timerString,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFeatures: [const FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.status == TimerStatus.running ? 'FOCUS' : (state.status == TimerStatus.paused ? 'PAUSED' : 'READY'),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 1.5),
                      ),
                    ],
                  ),
                  progressColor: state.isWorkTime ? Colors.deepPurple : Colors.teal,
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  circularStrokeCap: CircularStrokeCap.round,
                  animation: true,
                  animateFromLastPercent: true,
                  animationDuration: 500,
                ),
                const SizedBox(height: 60),
                
                // Controls
                if (state.status == TimerStatus.initial || state.status == TimerStatus.completed)
                  ElevatedButton.icon(
                    onPressed: () => context.read<TimerBloc>().add(TimerStarted()),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('START'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                           if (state.status == TimerStatus.running) {
                             context.read<TimerBloc>().add(TimerPaused());
                           } else {
                             context.read<TimerBloc>().add(TimerStarted());
                           }
                        },
                        icon: Icon(state.status == TimerStatus.running ? Icons.pause : Icons.play_arrow),
                        label: Text(state.status == TimerStatus.running ? 'PAUSE' : 'RESUME'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                        ),
                      ),
                      const SizedBox(width: 20),
                      TextButton(
                        onPressed: () => context.read<TimerBloc>().add(TimerReset()),
                        child: const Text('GIVE UP', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                  
                const SizedBox(height: 30),
                 Text(
                   'Sessions completed: ${state.sessionCount}',
                   style: const TextStyle(color: Colors.grey),
                 ),
              ],
            ),
          );
        },
      ),
    );
  }
}
