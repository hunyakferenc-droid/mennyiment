import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mennyiment/data_restore.dart';
import 'package:mennyiment/main.dart';
import 'package:mennyiment/menti_life_dialogue.dart';
import 'package:mennyiment/menti_life_stage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/adult_access_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    '200 bilingual lines cover all five styles and rotate without repetition',
    () async {
      final dialogue = await LifeDialogue.load();
      final hu = <String>{};
      final en = <String>{};
      for (final topic in LifeTopic.values) {
        for (final tone in LifeTone.values) {
          for (var i = 0; i < 4; i++) {
            hu.add(dialogue.reply(topic, tone, true));
          }
          for (var i = 0; i < 4; i++) {
            en.add(dialogue.reply(topic, tone, false));
          }
        }
      }
      expect(hu.length, 200);
      expect(en.length, 200);
      expect(
        LifeDialogue.topicOf('Szeretnék egy célt', LifeTopic.play),
        LifeTopic.goal,
      );
      expect(
        LifeDialogue.topicOf('an adventure', LifeTopic.mood),
        LifeTopic.journey,
      );
    },
  );

  test('Daylight transitions and explicit local memory storage', () async {
    expect(
      [6, 10, 18, 22].map((h) => LifeDaylight.at(DateTime(2026, 11, 30, h))),
      LifeDaylight.values,
    );
    SharedPreferences.setMockInitialValues({});
    await const LifeProfile(
      memory: true,
      nickname: 'Samu',
      goal: 'Learn a song',
    ).save();
    expect((await LifeProfile.read()).goal, 'Learn a song');
    await const LifeProfile(nickname: 'Samu', goal: 'Learn a song').save();
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(LifeProfile.key)!;
    expect(jsonDecode(stored).containsKey('nickname'), isFalse);
    expect(jsonDecode(stored).containsKey('goal'), isFalse);
    validateRestoreValue(LifeProfile.key, stored);
    expect(
      () => validateRestoreValue(LifeProfile.key, '{"v":1}'),
      throwsFormatException,
    );
  });

  testWidgets('Room sofa opens local chat and never writes a conversation', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({
      adultAccessKey: adultAccessValue,
      'mennyiment_locale_v1': 'en',
      'mennyiment_reduce_motion_v1': true,
    });
    await t.pumpWidget(const MennyiMentApp());
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('room-sofa')));
    await t.pumpAndSettle();
    final input = find.byKey(const ValueKey('life-chat-input'));
    expect(input, findsOneWidget);
    await t.enterText(input, 'Find an adventure');
    await t.tap(find.byKey(const ValueKey('life-chat-send')));
    await t.pumpAndSettle();
    expect(find.text('Find an adventure'), findsOneWidget);
    final recap = find.text('Recap');
    await t.ensureVisible(recap);
    await t.tap(recap);
    await t.pumpAndSettle();
    expect(find.textContaining('Topics covered: Adventure'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getKeys().contains(
        LifeProfile.key,
      ),
      isFalse,
    );
  });
}
