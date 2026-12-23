import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/timer_model.dart';

const durationMs = 60000;

class TimerRepository {
  static const _key = 'sand_timer';
  final _prefs = SharedPreferencesAsync();

  Future<TimerModel> load() async {
    try {
      final raw = await _prefs.getString(_key);
      final result = raw == null ? const TimerModel() : TimerModel.decode(raw);
      log("[TimerRepository] load -> ${result.encode()}");
      return result;
    } catch (e) {
      log("[TimerRepository] Error on load -> $e");
      rethrow;
    }
  }

  Future<void> save(TimerModel model) async {
    try {
      await _prefs.setString(_key, model.encode());
      log("[TimerRepository] save -> ${model.encode()}");
    } catch (e) {
      log("[TimerRepository] Error on save -> $e");
      rethrow;
    }
  }

  Future<void> clear() async {
    try {
      await _prefs.remove(_key);
      log("[TimerRepository] clear -> cleared");
    } catch (e) {
      log("[TimerRepository] Error on clear -> $e");
      rethrow;
    }
  }
}
