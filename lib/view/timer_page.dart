import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/timer_bloc.dart';
import '../main.dart';
import 'hourglass_painter.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TimerBloc, TimerState>(
          builder: (context, state) {
            if (state.status == TimerStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: box.maxWidth,
                    minHeight: box.maxHeight,
                  ),
                  child: _content(context, state, box.maxHeight),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TimerState state, double maxHeight) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final bloc = context.read<TimerBloc>();
    final idle = state.status == TimerStatus.idle;
    final finished = state.status == TimerStatus.finished;
    final low = state.topSeconds <= 10;
    final height = (maxHeight * 0.45).clamp(120.0, 320.0);
    final number = theme.textTheme.displaySmall;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            idle
                ? 'Siap'
                : finished
                ? 'Selesai'
                : 'Berjalan',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: finished ? theme.colorScheme.error : colors.info,
            ),
          ),
          if (state.errorMessage case final message?)
            Text(message, style: TextStyle(color: theme.colorScheme.error)),
          const SizedBox(height: 12),
          Text(
            '${state.topSeconds}',
            style: number?.copyWith(color: low ? colors.warning : null),
          ),
          const SizedBox(height: 8),
          Semantics(
            label:
                'Jam pasir, atas ${state.topSeconds} detik, bawah ${state.bottomSeconds} detik',
            // Mulai dari 180° menuju 360° supaya berakhir tegak tanpa loncatan.
            child: TweenAnimationBuilder<double>(
              key: ValueKey(state.flipCount),
              tween: Tween(begin: state.flipCount == 0 ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 300),
              builder: (_, t, child) =>
                  Transform.rotate(angle: pi * (1 + t), child: child),
              child: CustomPaint(
                size: Size(height * 0.6, height),
                painter: HourglassPainter(
                  progress: state.progress,
                  sand: low ? colors.warning : theme.colorScheme.secondary,
                  frame: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('${state.bottomSeconds}', style: number),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  // Garis tepi agar navy tetap terlihat di latar gelap.
                  side: theme.brightness == Brightness.dark
                      ? BorderSide(color: theme.colorScheme.outline)
                      : null,
                ),
                onPressed: idle ? () => bloc.add(const TimerStarted()) : null,
                child: const Text('Mulai'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.onSecondary,
                ),
                onPressed: idle ? null : () => bloc.add(const TimerReversed()),
                child: const Text('Reverse'),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurface,
                ),
                onPressed: idle ? null : () => bloc.add(const TimerUndone()),
                child: const Text('Undo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
