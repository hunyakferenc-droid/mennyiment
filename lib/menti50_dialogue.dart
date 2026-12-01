import 'package:flutter/services.dart';

import 'menti_life_dialogue.dart';

enum IdentityMoment {
  friday('Pénteki terv', 'Friday plans'),
  weekend('Hétvégi költés', 'Weekend spending'),
  morningAfter('Másnap reggel', 'The morning after'),
  saving('Megtakarítási cél elérve', 'Savings goal reached'),
  alcoholFree('Alkoholmentes nap', 'Alcohol-free day'),
  goal('A terven túl', 'Beyond my goal'),
  sport('Mozgás', 'Movement'),
  challenge('Sikerült a kihívás', 'Challenge complete'),
  difficult('Nehéz nap', 'A difficult day'),
  returning('Visszatérés', 'Coming back'),
  wardrobe('Új ruhadarab', 'A new outfit'),
  level('Szintlépés', 'Level-up'),
  record('Új játékrekord', 'A new game record'),
  checkIn('Reggel vagy este', 'Morning or evening');

  const IdentityMoment(this.hu, this.en);
  final String hu, en;

  String label(bool hungarian) => hungarian ? hu : en;
}

class IdentityDialogue {
  IdentityDialogue._(this.rows);
  final Map<IdentityMoment, List<LifeLine>> rows;
  final _next = <(IdentityMoment, LifeTone), int>{};

  static Future<IdentityDialogue> load() async => IdentityDialogue.parse(
    await rootBundle.loadString('assets/life_identity/dialogue.tsv'),
  );

  factory IdentityDialogue.parse(String raw) {
    final rows = <IdentityMoment, List<LifeLine>>{};
    final seenHu = <String>{}, seenEn = <String>{};
    IdentityMoment? topic;
    for (final line
        in raw
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)) {
      final cols = line.split('|');
      if (cols.length == 1) {
        topic = IdentityMoment.values
            .where((value) => value.name == line)
            .single;
        if (rows.containsKey(topic)) {
          throw const FormatException('Duplicate topic');
        }
        rows[topic] = [];
      } else {
        if (topic == null ||
            cols.length != 2 ||
            cols.any((text) => text.isEmpty) ||
            !seenHu.add(cols.first) ||
            !seenEn.add(cols.last)) {
          throw const FormatException('Invalid identity dialogue');
        }
        rows[topic]!.add((hu: cols.first, en: cols.last));
      }
    }
    if (rows.length != IdentityMoment.values.length ||
        rows.values.any((group) => group.length != 15)) {
      throw const FormatException('Incomplete identity dialogue');
    }
    return IdentityDialogue._(rows);
  }

  String line(IdentityMoment moment, LifeTone tone, bool hu) {
    final key = (moment, tone);
    final index = _next.update(
      key,
      (n) => (n + 1) % 15,
      ifAbsent: () => (tone.index * 3) % 15,
    );
    final pair = rows[moment]![index];
    return hu ? pair.hu : pair.en;
  }
}
