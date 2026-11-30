import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      activity: 'Adventure Woods',
      note: 'Practice this weekend',
    ).save();
    expect((await LifeProfile.read()).goal, 'Learn a song');
    expect((await LifeProfile.read()).activity, 'Adventure Woods');
    expect((await LifeProfile.read()).note, 'Practice this weekend');
    await const LifeProfile(nickname: 'Samu', goal: 'Learn a song').save();
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(LifeProfile.key)!;
    expect(jsonDecode(stored).containsKey('nickname'), isFalse);
    expect(jsonDecode(stored).containsKey('goal'), isFalse);
    expect(jsonDecode(stored).containsKey('activity'), isFalse);
    expect(jsonDecode(stored).containsKey('note'), isFalse);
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
    await t.runAsync(() => rootBundle.loadString('assets/life/dialogue.tsv'));
    await t.pumpWidget(const MennyiMentApp());
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('room-sofa')));
    final input = find.byKey(const ValueKey('life-chat-input'));
    for (var i = 0; i < 20 && input.evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 40));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await t.pump(const Duration(milliseconds: 400));
    expect(input, findsOneWidget);
    await t.enterText(input, 'Find an adventure');
    await t.tap(find.byKey(const ValueKey('life-chat-send')));
    await t.pump();
    expect(find.text('Find an adventure'), findsOneWidget);
    final recap = find.text('Recap');
    await t.ensureVisible(recap);
    await t.tap(recap);
    await t.pump();
    expect(find.textContaining('Topics covered: Adventure'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getKeys().contains(
        LifeProfile.key,
      ),
      isFalse,
    );
  });
}
