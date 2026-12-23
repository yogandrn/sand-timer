part of 'timer_bloc.dart';

sealed class TimerEvent {
  const TimerEvent();
}

final class TimerLoaded extends TimerEvent {
  const TimerLoaded();
}

final class TimerStarted extends TimerEvent {
  const TimerStarted();
}

final class TimerReversed extends TimerEvent {
  const TimerReversed();
}

final class TimerUndone extends TimerEvent {
  const TimerUndone();
}

final class TimerTicked extends TimerEvent {
  const TimerTicked();
}
