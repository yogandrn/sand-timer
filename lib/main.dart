import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/timer_bloc.dart';
import 'data/repository/timer_repository.dart';
import 'view/timer_page.dart';

void main() => runApp(const SandTimerApp());

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.warning, required this.info});

  final Color warning;
  final Color info;

  @override
  AppColors copyWith({Color? warning, Color? info}) =>
      AppColors(warning: warning ?? this.warning, info: info ?? this.info);

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          warning: Color.lerp(warning, other.warning, t)!,
          info: Color.lerp(info, other.info, t)!,
        );
}

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  const primary = Color(0xFF0D2A5C);
  return ThemeData(
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: Colors.white,
          secondary: const Color(0xFF4A6572),
          onSecondary: Colors.white,
          // Varian terang di dark mode agar teks tetap terbaca.
          error: Color(dark ? 0xFFF2B8B5 : 0xFFB3261E),
        ),
    extensions: [
      AppColors(
        warning: const Color(0xFFF9A825),
        info: Color(dark ? 0xFF4FC3F7 : 0xFF0277BD),
      ),
    ],
  );
}

class SandTimerApp extends StatelessWidget {
  const SandTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jam Pasir',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: BlocProvider(
        create: (_) => TimerBloc(TimerRepository())..add(const TimerLoaded()),
        child: const TimerPage(),
      ),
    );
  }
}
