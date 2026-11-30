import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mennyiment/data_backup.dart';
import 'package:mennyiment/data_restore.dart';
import 'package:mennyiment/main.dart';
import 'package:mennyiment/menti_universe_sound.dart';
import 'package:mennyiment/menti_xp_store.dart';
import 'package:mennyiment/menti_star_run.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/adult_access_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Completed arcade runs award XP once per local day', () async {
    SharedPreferences.setMockInitialValues({
      MentiXpStore.currentKey: '{"xp":45,"days":[],"completed":[]}',
    });
    final day = DateTime(2026, 11, 30);
    await Future.wait([
      MentiXpStore.completeStarRun(day),
      MentiXpStore.completeStarRun(day),
    ]);
    final result = await MentiXpStore.load();
    expect(result.xp, 50);
    expect(result.level, 2);
    expect(result.completed, {'2026-11-30:star-run'});
  });

  test('Backup includes arcade and sound settings with strict types', () async {
    SharedPreferences.setMockInitialValues({
      starRunRecordKey: 3,
      universeMuteKey: false,
      universeVolumeKey: .4,
    });
    final exported = await BackupExporter().capture();
    expect(BackupDocument.decode(exported.json).entryCount, 3);
    validateRestoreValue(starRunRecordKey, 3);
    validateRestoreValue(universeMuteKey, false);
    validateRestoreValue(universeVolumeKey, .4);
    expect(
      () => validateRestoreValue(starRunRecordKey, -1),
      throwsFormatException,
    );
    expect(
      () => validateRestoreValue(universeVolumeKey, 1.2),
      throwsFormatException,
    );
  });

  for (final language in ['hu', 'en']) {
    testWidgets('Universe at 320px / 200% ($language)', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const journal =
          '[{"name":"Tea","ml":250,"percent":0,"time":"2026-11-20T12:00:00"}]';
      SharedPreferences.setMockInitialValues({
        adultAccessKey: adultAccessValue,
        'mennyiment_locale_v1': language,
        'mennyiment_reduce_motion_v1': true,
        'mennyiment_drinks_v1': journal,
        starRunRecordKey: 7,
      });
      await tester.pumpWidget(const MennyiMentApp());
      await tester.pumpAndSettle();
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key));
        expect(target, findsOneWidget);
        if (!key.startsWith('nav-')) await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('universe-character-tap');
      expect(
        find.textContaining(language == 'hu' ? 'csengő' : 'doorbell'),
        findsOneWidget,
      );
      await tap('nav-world');
      for (final place in ['forest', 'observatory', 'arcade']) {
        await tap('universe-place-$place');
        expect(find.byKey(const ValueKey('universe-visitor')), findsOneWidget);
        final object = find.byKey(const ValueKey('universe-object'));
        await tester.scrollUntilVisible(
          object,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(object);
        await tap('universe-object');
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          1,
        );
      }
      await tap('nav-journal');
      await tap('universe-diary-open');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('mennyiment_drinks_v1'), journal);
      expect(prefs.getInt(starRunRecordKey), 7);
      expect(tester.takeException(), isNull);
    });
  }
}
