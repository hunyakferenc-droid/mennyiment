import 'menti_life_events.dart';

import 'dart:convert';
import 'dart:async';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

enum PositiveLifeAction {
  expense(4),
  story(5),
  rhythm(5),
  memory(5);

  const PositiveLifeAction(this.points);
  final int points;
}

/// MennyiMent? 7.2 – egyetlen XP-forrás a kezdőlap és a fejlődési oldal számára.
/// A migráció konzervatív: a két régi számláló maximumát őrzi meg,
/// így nem ad kétszer XP-t a korábban mindkét helyen jelölt napokért.
class MentiXpState {
  const MentiXpState({
    required this.xp,
    required this.days,
    required this.completed,
  });

  final int xp;
  final Set<String> days;
  final Set<String> completed;

  static int levelFor(int xp) => 1 + xp ~/ 50;
  static int levelXpFor(int xp) => xp % 50;
  static int remainingFor(int xp) => 50 - levelXpFor(xp);
  int get level => levelFor(xp);
  int get levelXp => levelXpFor(xp);
  int get remainingXp => remainingFor(xp);
  double get progress => levelXp / 50;
  bool checkedOn(DateTime date) => days.contains(MentiXpStore.dayKey(date));
  bool completedThisWeek(String id, DateTime date) =>
      completed.contains('${MentiXpStore.weekKey(date)}:$id');
}

class MentiXpStore {
  /// Presentation observers only; no new XP event or earning rule.
  static final changes = ValueNotifier<int>(0);
  static const _key = 'mennyiment_menti_xp_v2';
  static const currentKey = _key;

  /// Current-document read adapter only. Does not perform legacy migration.
  static MentiXpState readCurrent(Object raw) {
    if (raw is! String) throw const FormatException('Invalid XP document type');
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded['xp'] is! int ||
        decoded['xp'] < 0) {
      throw const FormatException('Invalid XP document');
    }
    for (final field in ['days', 'completed']) {
      final value = decoded[field];
      if (value != null &&
          (value is! List || !value.every((v) => v is String))) {
        throw const FormatException('Invalid XP events');
      }
    }
    return _fromData(decoded);
  }

  static const _reflectionKey = 'mennyiment_reflection_days_v1';
  static const _legacyProgressKey = 'mennyiment_menti_progress_v1';
  static const Map<String, int> weeklyPoints = {
    'review': 15,
    'cost': 15,
    'goal': 20,
  };

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Calendar arithmetic: a local week may have 167 or 169 elapsed hours.
  static DateTime weekStart(DateTime d) =>
      DateTime(d.year, d.month, d.day + 1 - d.weekday);

  static DateTime weekEnd(DateTime d) {
    final start = weekStart(d);
    return DateTime(start.year, start.month, start.day + 7);
  }

  static String weekKey(DateTime d) => dayKey(weekStart(d));

  static Map<String, dynamic> _decode(String? raw) {
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Hibás régi érték ne állítsa le a teljes appot.
    }
    return {};
  }

  static Set<String> _strings(dynamic value) =>
      value is List ? value.whereType<String>().toSet() : <String>{};

  static MentiXpState _fromData(Map<String, dynamic> data) => MentiXpState(
    xp: math.max(0, (data['xp'] as num?)?.toInt() ?? 0),
    days: _strings(data['days']),
    completed: _strings(data['completed']),
  );

  // Serialize every read/mutation in this isolate, including legacy migration.
  // A failed write must not block later retries.
  static Future<void>? _pending;
  static Future<T> _serial<T>(Future<T> Function() action) async {
    final previous = _pending;
    final gate = Completer<void>();
    _pending = gate.future;
    try {
      if (previous != null) await previous;
      return await action();
    } finally {
      // Do not retain a completed future from another caller's async zone.
      if (identical(_pending, gate.future)) _pending = null;
      gate.complete();
    }
  }

  static Future<MentiXpState> load() => _serial(_load);

  static Future<MentiXpState> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.get(_key);
    if (raw != null && (raw is! String || !_decode(raw).containsKey('xp'))) {
      throw const FormatException('Unreadable Menti XP');
    }
    final current = _decode(raw as String?);
    if (current.containsKey('xp')) return _fromData(current);

    final reflectionDays = (prefs.getStringList(_reflectionKey) ?? <String>[])
        .toSet();
    final old = _decode(prefs.getString(_legacyProgressKey));
    final oldLastCheckin = old['lastCheckin'];
    if (oldLastCheckin is String && oldLastCheckin.isNotEmpty) {
      reflectionDays.add(oldLastCheckin);
    }
    final legacyXp = math.max(0, (old['xp'] as num?)?.toInt() ?? 0);
    final state = MentiXpState(
      xp: legacyXp > reflectionDays.length * 10
          ? legacyXp
          : reflectionDays.length * 10,
      days: reflectionDays,
      completed: _strings(old['completed']),
    );
    await _save(state);
    return state;
  }

  static Future<void> _save(MentiXpState state, {int? milestoneFrom}) async {
    final prefs = await SharedPreferences.getInstance();
    late final bool result;
    try {
      result = await prefs.setString(
        _key,
        jsonEncode({
          ..._decode(prefs.getString(_key)),
          'xp': state.xp,
          'days': state.days.toList()..sort(),
          'completed': state.completed.toList()..sort(),
        }),
      );
    } catch (_) {
      await prefs.reload();
      rethrow;
    }
    if (!result) {
      // SharedPreferences updates its cache even when persistence returns false.
      await prefs.reload();
      throw StateError('A Menti XP mentése sikertelen.');
    }
    changes.value++;
    // Megtartjuk a korábbi napi önellenőrzés kulcsát is az átmenethez.
    await prefs.setStringList(_reflectionKey, state.days.toList()..sort());
    if (milestoneFrom != null && state.xp > milestoneFrom) {
      if (MentiXpState.levelFor(state.xp) >
          MentiXpState.levelFor(milestoneFrom)) {
        MentiLifeEvents.instance.emit(
          MentiLifeEvent.xpMilestone,
          token: 'level-${state.level}',
        );
      } else {
        MentiLifeEvents.instance.emit(
          MentiLifeEvent.xpEarned,
          token: 'xp-${state.xp}',
        );
      }
    }
  }

  /// Mindkét képernyő ugyanazt a napi eseményt használja.
  static Future<MentiXpState> checkInToday({DateTime? now}) {
    // Capture the local calendar day before waiting for another storage operation.
    final today = dayKey((now ?? DateTime.now()).toLocal());
    return _serial(() async {
      final current = await _load();
      if (current.days.contains(today)) return current;
      final updated = MentiXpState(
        xp: current.xp + 10,
        days: {...current.days, today},
        completed: current.completed,
      );
      await _save(updated, milestoneFrom: current.xp);
      return updated;
    });
  }

  /// One reward per local day for a successful, completed arcade run.
  static Future<MentiXpState> completeStarRun(DateTime day) =>
      _serial(() async {
        final current = await _load();
        final event = '${dayKey(day.toLocal())}:star-run';
        if (current.completed.contains(event)) return current;
        final updated = MentiXpState(
          xp: current.xp + 5,
          days: current.days,
          completed: {...current.completed, event},
        );
        await _save(updated, milestoneFrom: current.xp);
        return updated;
      });

  static Future<MentiXpState> completePositiveDay(
    PositiveLifeAction action,
    DateTime day,
  ) => _serial(() async {
    final current = await _load();
    final event = '${dayKey(day.toLocal())}:identity-${action.name}';
    if (current.completed.contains(event)) return current;
    final updated = MentiXpState(
      xp: current.xp + action.points,
      days: current.days,
      completed: {...current.completed, event},
    );
    await _save(updated, milestoneFrom: current.xp);
    return updated;
  });

  static Future<MentiXpState> completeWeekly(String id) => _serial(() async {
    final points = weeklyPoints[id];
    if (points == null) {
      throw ArgumentError.value(id, 'id', 'Ismeretlen kihívás');
    }
    final current = await _load();
    final event = '${weekKey(DateTime.now())}:$id';
    if (current.completed.contains(event)) return current;
    final updated = MentiXpState(
      xp: current.xp + points,
      days: current.days,
      completed: {...current.completed, event},
    );
    await _save(updated, milestoneFrom: current.xp);
    return updated;
  });
}
