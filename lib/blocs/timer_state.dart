part of 'timer_bloc.dart';

enum TimerStatus { loading, idle, running, finished }

class TimerState extends Equatable {
  const TimerState({
    this.status = TimerStatus.loading,
    this.topSeconds = 60,
    this.progress = 0,
    this.flipCount = 0,
    this.errorMessage,
  });

  final TimerStatus status;
  final int topSeconds;
  final double progress;
  final int flipCount;
  final String? errorMessage;

  int get bottomSeconds => 60 - topSeconds;

  @override
  List<Object?> get props => [
    status,
    topSeconds,
    progress,
    flipCount,
    errorMessage,
  ];
}
