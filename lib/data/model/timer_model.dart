import 'dart:convert';

import '../repository/timer_repository.dart';

class TimerModel {
  const TimerModel({
    this.started = false,
    this.top = durationMs,
    this.epoch = 0,
  });

  factory TimerModel.decode(String source) {
    final json = jsonDecode(source);
    if (json case {
      'started': final bool started,
      'top': final int top,
      'epoch': final int anchor,
    } when top >= 0 && top <= durationMs) {
      return TimerModel(started: started, top: top, epoch: anchor);
    }
    throw const FormatException('Data timer tidak valid');
  }

  final bool started;
  final int top;
  final int epoch;

  String encode() =>
      jsonEncode({'started': started, 'top': top, 'epoch': epoch});

  int remaining(int now) {
    if (!started) return durationMs;
    final elapsed = now > epoch ? now - epoch : 0;
    return (top - elapsed).clamp(0, durationMs);
  }

  int topSeconds(int now) => (remaining(now) / 1000).ceil();

  TimerModel start(int now) => TimerModel(started: true, epoch: now);

  TimerModel reverse(int now) => TimerModel(
    started: true,
    top: durationMs - topSeconds(now) * 1000,
    epoch: now,
  );
}
