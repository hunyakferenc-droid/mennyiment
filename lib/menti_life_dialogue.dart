import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'menti_life_stage.dart' show LifeDaylight;

enum LifeTone {
  friendly,
  witty,
  calm,
  motivating,
  reserved;

  String label(bool hu) => switch (this) {
    friendly => hu ? 'Barátságos' : 'Friendly',
    witty => hu ? 'Vagány' : 'Witty',
    calm => hu ? 'Nyugodt' : 'Calm',
    motivating => hu ? 'Motiváló' : 'Encouraging',
    reserved => hu ? 'Visszafogott' : 'Reserved',
  };
}

enum LifeTopic {
  morning,
  day,
  evening,
  night,
  returning,
  mood,
  play,
  journey,
  goal,
  result;

  static LifeTopic greeting(LifeDaylight daylight) =>
      LifeTopic.values[daylight.index];
}

typedef LifeLine = ({String hu, String en});

class LifeDialogue {
  LifeDialogue(this._lines);
  final Map<LifeTopic, List<LifeLine>> _lines;
  final Map<(LifeTopic, LifeTone), int> _next = {};
  final _random = Random();

  static Future<LifeDialogue> load() async => LifeDialogue.parse(
    await rootBundle.loadString('assets/life/dialogue.tsv'),
  );

  factory LifeDialogue.parse(String source) {
    final lines = <LifeTopic, List<LifeLine>>{};
    LifeTopic? topic;
    final seen = <String>{};
    for (final row in const LineSplitter().convert(source)) {
      if (row.trim().isEmpty) continue;
      final parts = row.split('|').map((part) => part.trim()).toList();
      if (parts.length == 1) {
        topic = LifeTopic.values.byName(parts.single);
        lines[topic] = [];
      } else {
        if (topic == null ||
            parts.length != 2 ||
            parts.any((text) => text.isEmpty) ||
            !seen.add(parts.first)) {
          throw const FormatException('Invalid Menti dialogue');
        }
        lines[topic]!.add((hu: parts[0], en: parts[1]));
      }
    }
    if (lines.length != LifeTopic.values.length ||
        lines.values.any(
          (items) => items.length != LifeTone.values.length * 4,
        )) {
      throw const FormatException('Incomplete Menti dialogue');
    }
    return LifeDialogue(lines);
  }

  String reply(LifeTopic topic, LifeTone tone, bool hu) {
    final key = (topic, tone);
    final index = _next[key] ?? _random.nextInt(4);
    _next[key] = (index + 1) % 4;
    final entry = _lines[topic]![tone.index * 4 + index];
    return hu ? entry.hu : entry.en;
  }

  static LifeTopic topicOf(String message, LifeTopic fallback) {
    bool contains(String pattern) =>
        RegExp(pattern, caseSensitive: false, unicode: true).hasMatch(message);
    if (contains(r'játék|csillagfut|star run|play|game|rhythm|ritmus')) {
      return LifeTopic.play;
    }
    if (contains(r'kaland|térkép|erdő|adventure|woods|journey|map')) {
      return LifeTopic.journey;
    }
    if (contains(r'cél|terv|goal|plan')) return LifeTopic.goal;
    if (contains(r'fáradt|nyugi|közérzet|napom|mood|tired|feel|my day')) {
      return LifeTopic.mood;
    }
    return fallback;
  }
}

class LifeProfile {
  const LifeProfile({
    this.tone = LifeTone.friendly,
    this.voice = false,
    this.volume = .65,
    this.memory = false,
    this.nickname = '',
    this.favorite = '',
    this.goal = '',
    this.activity = '',
    this.note = '',
  });

  static const key = 'mennyiment_life_profile_v1';
  static final changes = ValueNotifier(0);
  final LifeTone tone;
  final bool voice, memory;
  final double volume;
  final String nickname, favorite, goal, activity, note;

  factory LifeProfile.decode(Object? value) {
    if (value == null) return const LifeProfile();
    if (value is! String) throw const FormatException('Invalid Menti profile');
    final data = jsonDecode(value);
    if (data is! Map<String, dynamic> ||
        data['v'] != 1 ||
        data['voice'] is! bool ||
        data['memory'] is! bool ||
        data['volume'] is! num) {
      throw const FormatException('Invalid Menti profile');
    }
    final volume = (data['volume'] as num).toDouble();
    if (!volume.isFinite || volume < 0 || volume > 1) {
      throw const FormatException('Invalid Menti volume');
    }
    final tone = LifeTone.values.where((tone) => tone.name == data['tone']);
    if (tone.isEmpty) throw const FormatException('Invalid Menti tone');
    String field(String name, int limit) {
      final content = data[name] ?? '';
      if (content is! String || content.length > limit) {
        throw const FormatException('Invalid Menti memory field');
      }
      return data['memory'] == true ? content : '';
    }

    return LifeProfile(
      tone: tone.single,
      voice: data['voice'] as bool,
      volume: volume,
      memory: data['memory'] as bool,
      nickname: field('nickname', 40),
      favorite: field('favorite', 24),
      goal: field('goal', 200),
      activity: field('activity', 100),
      note: field('note', 240),
    );
  }

  static Future<LifeProfile> read() async {
    final prefs = await SharedPreferences.getInstance();
    return LifeProfile.decode(prefs.get(key));
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode({
      'v': 1,
      'tone': tone.name,
      'voice': voice,
      'volume': volume,
      'memory': memory,
      if (memory) ...{
        'nickname': nickname,
        'favorite': favorite,
        'goal': goal,
        'activity': activity,
        'note': note,
      },
    });
    LifeProfile.decode(raw);
    if (!await prefs.setString(key, raw)) {
      throw StateError('Profile write failed');
    }
    changes.value++;
  }
}
