class TimerModel {
  final int duration;
  final int remaining;
  final bool isWorkTime;

  TimerModel({
    required this.duration,
    required this.remaining,
    required this.isWorkTime,
  });

  TimerModel copyWith({
    int? duration,
    int? remaining,
    bool? isWorkTime,
  }) {
    return TimerModel(
      duration: duration ?? this.duration,
      remaining: remaining ?? this.remaining,
      isWorkTime: isWorkTime ?? this.isWorkTime,
    );
  }
}
