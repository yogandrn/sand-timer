import 'dart:async';
import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/model/timer_model.dart';
import '../data/repository/timer_repository.dart';
part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  TimerBloc(this._repository, {DateTime Function() now = DateTime.now})
    : _now = now,
      super(const TimerState()) {
    on<TimerLoaded>(_onLoaded);
    on<TimerStarted>(_onStarted);
    on<TimerReversed>(_onReversed);
    on<TimerUndone>(_onUndo);
    on<TimerTicked>(_onTicked);
  }

  final TimerRepository _repository;
  final DateTime Function() _now;
  TimerModel _model = const TimerModel();
  Timer? _ticker;

  int get _nowMs => _now().millisecondsSinceEpoch;

  bool get _canAct =>
      state.status == TimerStatus.running ||
      state.status == TimerStatus.finished;

  Future<void> _onLoaded(TimerLoaded event, Emitter<TimerState> emit) async {
    if (state.status != TimerStatus.loading) return;
    String? error;
    try {
      _model = await _repository.load();
      log("[TimerBloc] _onLoaded -> ${_model.encode()}");
    } catch (e) {
      log("[TimerBloc] Error on _onLoaded -> $e");
      error = 'Gagal membaca data timer.';
    }
    emit(_snapshot(errorMessage: error));
  }

  Future<void> _onStarted(TimerStarted event, Emitter<TimerState> emit) async {
    if (state.status != TimerStatus.idle) return;
    try {
      _model = _model.start(_nowMs);
      emit(_snapshot());
      log("[TimerBloc] _onStarted -> ${_model.encode()}");
      await _persist(() => _repository.save(_model), emit);
    } catch (e) {
      log("[TimerBloc] Error on _onStarted -> $e");
    }
  }

  Future<void> _onReversed(
    TimerReversed event,
    Emitter<TimerState> emit,
  ) async {
    if (!_canAct) return;
    try {
      _model = _model.reverse(_nowMs);
      emit(_snapshot(flipCount: state.flipCount + 1));
      log("[TimerBloc] _onReversed -> ${_model.encode()}");
      await _persist(() => _repository.save(_model), emit);
    } catch (e) {
      log("[TimerBloc] Error on _onReversed -> $e");
    }
  }

  Future<void> _onUndo(TimerUndone event, Emitter<TimerState> emit) async {
    if (!_canAct) return;
    try {
      _model = const TimerModel();
      emit(_snapshot());
      log("[TimerBloc] _onUndo -> ${_model.encode()}");
      await _persist(_repository.clear, emit);
    } catch (e) {
      log("[TimerBloc] Error on _onUndo -> $e");
    }
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    if (state.status != TimerStatus.running) return;
    try {
      final next = _snapshot(errorMessage: state.errorMessage);
      emit(next);
      log("[TimerBloc] _onTicked -> ${next.topSeconds}s (${next.status.name})");
    } catch (e) {
      log("[TimerBloc] Error on _onTicked -> $e");
    }
  }

  Future<void> _persist(
    Future<void> Function() write,
    Emitter<TimerState> emit,
  ) async {
    try {
      await write();
      log("[TimerBloc] _persist -> ${_model.encode()}");
    } catch (e) {
      log("[TimerBloc] Error on _persist -> $e");
      emit(_snapshot(errorMessage: 'Gagal menyimpan data timer.'));
    }
  }

  TimerState _snapshot({int? flipCount, String? errorMessage}) {
    final now = _nowMs;
    final remaining = _model.remaining(now);
    return TimerState(
      status: !_model.started
          ? TimerStatus.idle
          : remaining > 0
          ? TimerStatus.running
          : TimerStatus.finished,
      topSeconds: _model.topSeconds(now),
      progress: 1 - remaining / durationMs,
      flipCount: flipCount ?? state.flipCount,
      errorMessage: errorMessage,
    );
  }

  @override
  void onChange(Change<TimerState> change) {
    super.onChange(change);
    try {
      if (change.nextState.status == TimerStatus.running) {
        _ticker ??= Timer.periodic(
          const Duration(milliseconds: 100),
          (_) => add(const TimerTicked()),
        );
      } else {
        _ticker?.cancel();
        _ticker = null;
      }
      log(
        "[TimerBloc] onChange -> ${change.currentState.status.name} to ${change.nextState.status.name}",
      );
    } catch (e) {
      log("[TimerBloc] Error on onChange -> $e");
    }
  }

  @override
  Future<void> close() {
    try {
      _ticker?.cancel();
      log("[TimerBloc] close -> ticker cancelled");
    } catch (e) {
      log("[TimerBloc] Error on close -> $e");
    }
    return super.close();
  }
}
