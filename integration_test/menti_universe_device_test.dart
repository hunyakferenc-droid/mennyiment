import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mennyiment/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tool/menti_home_review.dart' as review;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Universe home, world, game and journal in a native session', (
    t,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'mennyiment_access_v1',
      '{"version":1,"audience":"adult","complete":true}',
    );
    await prefs.setString('mennyiment_locale_v1', 'en');
    await prefs.setBool('mennyiment_reduce_motion_v1', true);
    const journal =
        '[{"name":"Tea","ml":250,"percent":0,"time":"2026-11-20T12:00:00"}]';
    await prefs.setString('mennyiment_drinks_v1', journal);
    await review.main();
    await t.pumpAndSettle();

    Future<void> tap(String key, {bool scroll = false}) async {
      final target = find.byKey(ValueKey(key));
      if (scroll) {
        final list = find.byType(Scrollable).first;
        if (target.evaluate().isEmpty) {
          final position = t.state<ScrollableState>(list).position;
          position.jumpTo(position.minScrollExtent);
          await t.pumpAndSettle();
        }
        if (target.evaluate().isEmpty) {
          await t.scrollUntilVisible(target, 150, scrollable: list);
        }
        await t.ensureVisible(target);
        await t.pumpAndSettle();
      }
      for (var attempt = 0; attempt < 30; attempt++) {
        final widget = target.evaluate().singleOrNull?.widget;
        if (widget is! ButtonStyleButton || widget.onPressed != null) break;
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(target.hitTestable(), findsOneWidget, reason: 'Control $key');
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap('universe-character-tap');
    await tap('life-open-chat', scroll: true);
    await t.enterText(
      find.byKey(const ValueKey('life-chat-input')),
      'a game idea',
    );
    await tap('life-chat-send');
    expect(find.text('a game idea'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('room-decor', scroll: true);
    const roomKey = 'mennyiment_life_complete_room_v1';
    bool lampPlaced() =>
        prefs.getString(roomKey)?.contains('"starLamp"') ?? false;
    Future<void> checkLamp(bool expected) async {
      for (var attempt = 0; attempt < 30; attempt++) {
        await prefs.reload();
        if (lampPlaced() == expected) break;
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(lampPlaced(), expected);
      await t.pumpAndSettle();
    }

    await prefs.reload();
    if (lampPlaced()) {
      // The upgrade fixture can already have the lamp installed.
      await tap('room-decor-star-lamp', scroll: true);
      await checkLamp(false);
    }
    await tap('room-decor-star-lamp', scroll: true);
    await checkLamp(true);
    expect(find.text('In your room'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('room-calendar', scroll: true);
    await tap('room-event-try', scroll: true);
    expect(find.byType(BackButton), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('room-event-complete', scroll: true);
    expect(find.text('Today’s event completed.'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('room-savings', scroll: true);
    await tap('savings-new-goal', scroll: true);
    final title = find.byKey(const ValueKey('savings-title'));
    final target = find.byKey(const ValueKey('savings-target'));
    if (title.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        title,
        120,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(title);
    await t.enterText(title, 'Cabin trip');
    if (target.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        target,
        100,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(target);
    await t.enterText(target, '65000');
    await tap('savings-save-goal', scroll: true);
    final goal = find.text('Cabin trip');
    for (var attempt = 0; attempt < 30; attempt++) {
      if (prefs
              .getString('mennyiment_savings_goals_v1')
              ?.contains('Cabin trip') ==
          true) {
        break;
      }
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(
      prefs.getString('mennyiment_savings_goals_v1'),
      contains('Cabin trip'),
    );
    if (goal.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        goal,
        150,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(goal, findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('identity-add-expense', scroll: true);
    await t.enterText(
      find.byKey(const ValueKey('identity-expense-name')),
      'Native cinema',
    );
    await t.enterText(
      find.byKey(const ValueKey('identity-expense-amount')),
      '3200',
    );
    await tap('identity-expense-save');
    for (
      var attempt = 0;
      attempt < 30 && find.text('Native cinema').evaluate().isEmpty;
      attempt++
    ) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Native cinema'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();

    await tap('nav-world');
    await tap('identity-open-club', scroll: true);
    await tap('identity-story-bench', scroll: true);
    await tap('identity-story-choice-1', scroll: true);
    expect(find.textContaining('The sofa wins'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('universe-place-observatory', scroll: true);
    await tap('universe-object', scroll: true);
    expect(find.textContaining('stars aren’t in a hurry'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('nav-games');
    await tap('mai-play', scroll: true);
    final strings = appStrings(t.element(find.byType(AppBar)));
    final rhythmButtons = {
      strings.rhythmStretch: 'mai-hit-stretch',
      strings.rhythmLeft: 'mai-hit-left',
      strings.rhythmRight: 'mai-hit-right',
    };
    for (var round = 1; round <= 3; round++) {
      final cues = [
        for (var i = 0; i < round; i++)
          t
              .widget<Text>(find.byKey(ValueKey('mai-cue-$i')))
              .data!
              .split('. ')
              .last,
      ];
      await tap('mai-ready', scroll: true);
      for (final cue in cues) {
        await tap(rhythmButtons[cue]!, scroll: true);
      }
    }
    expect(find.text('Result: 3 / 3'), findsOneWidget);
    await tap('mai-end-week', scroll: true);
    expect(find.byKey(const ValueKey('nav-games')), findsOneWidget);

    await tap('mai-memory', scroll: true);
    await tap('memory-symbol-0', scroll: true);
    final memoryStart = find.byKey(const ValueKey('memory-start'));
    await t.ensureVisible(memoryStart);
    await t.pump();
    await t.tap(memoryStart);
    await t.pump();
    final pattern = <int>[];
    for (var i = 0; i < 3; i++) {
      final cue = t.widget<Text>(find.byKey(const ValueKey('memory-cue'))).data;
      pattern.add(['Circle', 'Triangle', 'Square'].indexOf(cue!));
      await t.pump(const Duration(milliseconds: 950));
    }
    for (final symbol in pattern) {
      await tap('memory-symbol-$symbol', scroll: true);
    }
    expect(find.text('Pattern matched!'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();

    await tap('universe-star-run', scroll: true);
    final start = find.byKey(const ValueKey('star-run-start'));
    if (start.hitTestable().evaluate().isEmpty) {
      await t.scrollUntilVisible(
        start,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await t.ensureVisible(start);
    }
    await t.tap(start);
    await t.pump();
    // Advance the actual frame loop, including several spawn/collision waves.
    for (var frame = 0; frame < 520; frame++) {
      if (frame == 60) {
        final field = find.byKey(const ValueKey('star-run-field'));
        await t.drag(field, const Offset(110, 0));
      }
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
    expect(find.text('Play again'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('nav-journal');
    await tap('universe-diary-open');
    await prefs.reload();
    expect(prefs.getString('mennyiment_drinks_v1'), journal);
    expect(
      prefs.getString('mennyiment_life_complete_room_v1'),
      contains('starLamp'),
    );
    expect(
      prefs.getString('mennyiment_savings_goals_v1'),
      contains('Cabin trip'),
    );
    expect(
      prefs.getString('mennyiment_identity_ledger_v1'),
      contains('Native cinema'),
    );
    expect(
      prefs.getString('mennyiment_identity_stories_v1'),
      contains('"bench":1'),
    );
    expect(t.takeException(), isNull);
  });
}
