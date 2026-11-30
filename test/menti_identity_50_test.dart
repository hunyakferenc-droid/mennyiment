import 'package:flutter/material.dart';
import 'package:mennyiment/l10n/generated/app_localizations.dart';
import 'package:mennyiment/menti_animation_player.dart';
import 'package:mennyiment/menti_complete_looks.dart';
import 'package:mennyiment/menti_identity/menti_avatar_renderer.dart';
import 'package:mennyiment/menti_identity/menti_identity.dart';
import 'package:mennyiment/menti_identity/menti_premium_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mennyiment/data_backup.dart';
import 'package:mennyiment/data_restore.dart';
import 'package:mennyiment/drink_journal.dart';
import 'package:mennyiment/menti50_dialogue.dart';
import 'package:mennyiment/menti50_finance.dart';
import 'package:mennyiment/menti50_progress.dart';
import 'package:mennyiment/menti50_stories.dart';
import 'package:mennyiment/menti_life_dialogue.dart';
import 'package:mennyiment/menti_xp_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'a layered draft renders while the equipped full look stays active',
    (tester) async {
      const look = CompleteLookSelection(
        active: true,
        lookId: 'boy-festival-v1',
      );
      SharedPreferences.setMockInitialValues({
        CompleteLookStore.key: look.encode(),
      });
      final store = CompleteLookStore();
      await store.load();
      final selected = MentiIdentityProfile(
        visual: MentiVisualProfile({'outfit': 'basic-alt'}),
      );
      await tester.pumpWidget(
        CompleteLookScope(
          store: store,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Row(
                children: [
                  MentiAvatarRenderer(
                    profile: MentiIdentityProfile(),
                    size: 100,
                  ),
                  MentiAvatarRenderer(
                    profile: selected,
                    size: 100,
                    respectCompleteLook: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(MentiAnimationPlayer), findsOneWidget);
      final gate = tester.widget<MentiMaterialGate>(
        find.byType(MentiMaterialGate),
      );
      final composition = gate.child as MentiPremiumComposition;
      expect(composition.profile.visual.value('outfit'), 'basic-alt');
      expect(store.selection.active, isTrue);
      expect(store.selection.lookId, look.lookId);
      await tester.pumpWidget(const SizedBox.shrink());
      store.dispose();
    },
  );

  test('210 distinct bilingual lines can be reached offline', () async {
    final collection = await IdentityDialogue.load();
    final hu = <String>{}, en = <String>{};
    for (final moment in IdentityMoment.values) {
      for (var index = 0; index < 15; index++) {
        hu.add(collection.line(moment, LifeTone.friendly, true));
        en.add(collection.line(moment, LifeTone.friendly, false));
      }
    }
    expect(hu, hasLength(210));
    expect(en, hasLength(210));
  });

  test('12 bilingual stories can persist either ending', () async {
    final stories = await IdentityStory.load();
    expect(stories, hasLength(12));
    for (final story in stories) {
      await StoryHistory.choose(story.id, 0);
      expect((await StoryHistory.read())[story.id], 0);
      await StoryHistory.choose(story.id, 1);
      expect((await StoryHistory.read())[story.id], 1);
    }
    expect(await StoryHistory.read(), hasLength(12));
    expect(() => StoryHistory.decode('{"receipt":2}'), throwsFormatException);
  });

  test(
    'ledger uses calendar periods and counts missing prices separately',
    () async {
      final monday = DateTime(2026, 11, 30), sunday = DateTime(2026, 11, 29);
      final (previous, start, end) = ledgerWindow(monday, LifeWindow.week);
      expect(
        (previous, start, end),
        (DateTime(2026, 11, 23), monday, DateTime(2026, 12, 7)),
      );
      final (previousMonth, thisMonth, nextMonth) = ledgerWindow(
        monday,
        LifeWindow.month,
      );
      expect(
        (previousMonth, thisMonth, nextMonth),
        (DateTime(2026, 10), DateTime(2026, 11), DateTime(2026, 12)),
      );
      final ledger = await LifestyleLedger.change(
        (_) => LifestyleLedger(
          entries: [
            OtherExpense('ticket', 'Ticket', 1200, monday),
            OtherExpense('travel', 'Travel', 500, sunday),
          ],
          plans: const {'2026-11-30': WeekendPlan(goal: 'Walk', limit: 5000)},
        ),
      );
      final drinks = [
        Drink('Water', 200, 0, time: monday, priceFt: 400),
        Drink('Tea', 250, 0, time: monday),
        Drink('Coffee', 100, 0, time: sunday, priceFt: 450),
      ];
      expect(ledger.total(drinks, start, end), (
        drinks: 400,
        other: 1200,
        missing: 1,
      ));
      expect(ledger.total(drinks, previous, start), (
        drinks: 450,
        other: 500,
        missing: 0,
      ));
      expect((await LifestyleLedger.read()).plans['2026-11-30']?.limit, 5000);
      expect(
        () => validateRestoreValue(LifestyleLedger.key, 'broken'),
        throwsFormatException,
      );
      expect(BackupDocument.ownedKey(LifestyleLedger.key), isTrue);
      expect(BackupDocument.ownedKey(StoryHistory.key), isTrue);
    },
  );

  test(
    'positive milestones reuse existing XP and deduplicate concurrent claims',
    () async {
      SharedPreferences.setMockInitialValues({
        MentiXpStore.currentKey: '{"xp":48,"days":[],"completed":["kept"]}',
      });
      final now = DateTime(2026, 11, 30);
      await Future.wait([
        MentiXpStore.completePositiveDay(PositiveLifeAction.expense, now),
        MentiXpStore.completePositiveDay(PositiveLifeAction.expense, now),
        MentiXpStore.completePositiveDay(PositiveLifeAction.story, now),
      ]);
      final xp = await MentiXpStore.load();
      expect(xp.xp, 57);
      expect(xp.level, 2);
      expect(xp.completed, contains('kept'));
      expect(identityBadges, hasLength(25));
      expect(MentiXpState.levelFor(identityBadges.last.$1), 30);
    },
  );
}
