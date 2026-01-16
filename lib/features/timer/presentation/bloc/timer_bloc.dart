import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_review/in_app_review.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/timer_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/gamification_service.dart';
import '../../../../core/services/sensor_service.dart';
import '../../../../injection_container.dart';
import '../../../premium/data/purchase_manager.dart';

// --- Events ---
abstract class TimerEvent extends Equatable {
  const TimerEvent();
  @override
  List<Object> get props => [];
}

class TimerStarted extends TimerEvent {}
class TimerPaused extends TimerEvent {}
class TimerReset extends TimerEvent {}
class TimerResumedApp extends TimerEvent {} // New event for App Resume
class _TimerTicked extends TimerEvent {
  final int duration;
  const _TimerTicked({required this.duration});
  @override
  List<Object> get props => [duration];
}
class TimerTypeChanged extends TimerEvent {
  final bool isWork;
  const TimerTypeChanged(this.isWork);
  @override
  List<Object> get props => [isWork];
}

// --- States ---
enum TimerStatus { initial, running, paused, completed }

class TimerState extends Equatable {
  final int duration;
  final int remaining;
  final TimerStatus status;
  final bool isWorkTime;
  final int sessionCount;

  const TimerState({
    required this.duration,
    required this.remaining,
    required this.status,
    required this.isWorkTime,
    required this.sessionCount,
  });

  factory TimerState.initial(StorageService storage) {
    int work = storage.workDuration * 60;
    return TimerState(
      duration: work,
      remaining: work,
      status: TimerStatus.initial,
      isWorkTime: true,
      sessionCount: storage.totalSessions,
    );
  }

  TimerState copyWith({
    int? duration,
    int? remaining,
    TimerStatus? status,
    bool? isWorkTime,
    int? sessionCount,
  }) {
    return TimerState(
      duration: duration ?? this.duration,
      remaining: remaining ?? this.remaining,
      status: status ?? this.status,
      isWorkTime: isWorkTime ?? this.isWorkTime,
      sessionCount: sessionCount ?? this.sessionCount,
    );
  }

  double get progress => duration > 0 ? (duration - remaining) / duration : 0;
  String get timerString {
    final minutes = (remaining / 60).floor();
    final seconds = remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object> get props => [duration, remaining, status, isWorkTime, sessionCount];
}

// --- BLoC ---
class TimerBloc extends Bloc<TimerEvent, TimerState> {
  final StorageService storageService;
  final PurchaseManager purchaseManager;
  final AudioService audioService;
  final TimerService timerService; // Injected
  final NotificationService notificationService; // Injected
  final SensorService sensorService; // Injected

  StreamSubscription<int>? _tickerSubscription;
  bool _flipToFocusEnabled = false;

  TimerBloc({
    required this.storageService,
    required this.purchaseManager,
    required this.audioService,
    required this.timerService,
    required this.notificationService,
    required this.sensorService,
  }) : super(TimerState.initial(storageService)) {
    on<TimerStarted>(_onStarted);
    on<TimerPaused>(_onPaused);
    on<TimerReset>(_onReset);
    on<_TimerTicked>(_onTicked);
    on<TimerTypeChanged>(_onTypeChanged);
    on<TimerResumedApp>(_onResumedApp);
    
    // Flip-to-Focus özelliğini başlat
    _initFlipToFocus();
  }

  Future<void> _initFlipToFocus() async {
    _flipToFocusEnabled = storageService.flipToFocusEnabled;
    
    if (_flipToFocusEnabled && purchaseManager.isPremium) {
      await sensorService.startFlipDetection((isFaceDown) {
        // Telefon yüzü aşağı çevrildiğinde ve timer çalışmıyorsa başlat
        if (isFaceDown && state.status != TimerStatus.running) {
          add(TimerStarted());
        }
        // Telefon kaldırıldığında ve timer çalışıyorsa duraklat
        else if (!isFaceDown && state.status == TimerStatus.running) {
          add(TimerPaused());
        }
      });
    }
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    sensorService.stopFlipDetection();
    return super.close();
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    if (state.status == TimerStatus.running) return;
    
    timerService.startTimer(state.remaining, state.isWorkTime); // Save end time
    
    emit(state.copyWith(status: TimerStatus.running));
    
    _tickerSubscription?.cancel();
    _tickerSubscription = Stream.periodic(const Duration(seconds: 1), (x) => x).listen((_) {
      add(_TimerTicked(duration: state.remaining - 1));
    });
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state.status == TimerStatus.running) {
      _tickerSubscription?.cancel();
      timerService.stopTimer(); // Clear end time
      emit(state.copyWith(status: TimerStatus.paused));
      audioService.stop();
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    timerService.stopTimer();
    audioService.stop();
    
    int newDuration = state.isWorkTime 
        ? storageService.workDuration * 60 
        : storageService.breakDuration * 60;
        
    emit(state.copyWith(
      status: TimerStatus.initial,
      duration: newDuration,
      remaining: newDuration,
    ));
  }

  void _onTicked(_TimerTicked event, Emitter<TimerState> emit) {
    if (event.duration > 0) {
      emit(state.copyWith(remaining: event.duration));
    } else {
      _finishTimer(emit);
    }
  }

  void _onTypeChanged(TimerTypeChanged event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    timerService.stopTimer();
    audioService.stop();
    
    final isWork = event.isWork;
    final minutes = isWork 
        ? storageService.workDuration 
        : storageService.breakDuration;
    final duration = minutes * 60;

    emit(state.copyWith(
      isWorkTime: isWork,
      status: TimerStatus.initial,
      duration: duration,
      remaining: duration,
    ));
  }

  void _onResumedApp(TimerResumedApp event, Emitter<TimerState> emit) {
    final remaining = timerService.calculateRemainingTime();
    
    // If null, it means timer wasn't running
    if (remaining == null) return;

    if (remaining <= 0) {
      _finishTimer(emit);
    } else {
      // Still running, update remaining time and ensure ticker is on
      emit(state.copyWith(remaining: remaining, status: TimerStatus.running));
      if (_tickerSubscription == null || _tickerSubscription!.isPaused) {
         _tickerSubscription?.cancel();
         _tickerSubscription = Stream.periodic(const Duration(seconds: 1), (x) => x).listen((_) {
            add(_TimerTicked(duration: state.remaining - 1));
         });
      }
    }
  }

  Future<void> _requestReview() async {
    final InAppReview inAppReview = InAppReview.instance;
    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    }
  }

  void _finishTimer(Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    timerService.stopTimer();
    audioService.stop();
    
    // Play sound & Notification
    audioService.playAlarm(); // Updated to use new Alarm method
    notificationService.showTimerComplete();

    // If work session finished, increment count
    if (state.isWorkTime) {
      storageService.incrementSession();
      
      // Phase 5: Gamification - Award XP and update streak
      final gamificationService = sl<GamificationService>();
      gamificationService.awardSessionXP();
      gamificationService.updateStreak();
      
      // Save session timestamp for heatmap
      storageService.saveSessionTimestamp(DateTime.now());
      
      // Check for In-App Review (e.g., every 3rd session or specifically the 3rd)
      final sessionCount = storageService.totalSessions;
      if (sessionCount == 3 || (sessionCount > 0 && sessionCount % 20 == 0)) {
        _requestReview();
      }

      emit(state.copyWith(
        status: TimerStatus.completed,
        remaining: 0,
        sessionCount: sessionCount,
      ));
    } else {
      emit(state.copyWith(status: TimerStatus.completed, remaining: 0));
    }
  }
}
