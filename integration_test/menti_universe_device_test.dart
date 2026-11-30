import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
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
      if (scroll && target.hitTestable().evaluate().isEmpty) {
        await t.scrollUntilVisible(
          target,
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await t.ensureVisible(target);
        await t.pumpAndSettle();
      }
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap('universe-character-tap');
    await tap('nav-world');
    await tap('universe-place-observatory');
    await tap('universe-object', scroll: true);
    expect(find.textContaining('stars aren’t in a hurry'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('nav-games');
    await tap('universe-star-run', scroll: true);
    await t.tap(find.byKey(const ValueKey('star-run-start')));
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
    expect(t.takeException(), isNull);
  });
}
