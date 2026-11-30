import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'daily_menti_store.dart';
import 'drink_journal.dart';
import 'menti50_finance.dart';
import 'menti_design.dart';
import 'menti_life_complete.dart';
import 'menti_onboarding.dart' show identityStarterGoalKey;
import 'menti_xp_store.dart';
import 'savings_goals.dart';

class MentiIdentityDashboard extends StatefulWidget {
  const MentiIdentityDashboard({
    super.key,
    required this.drinks,
    required this.adult,
    required this.refresh,
    required this.onDaily,
    required this.onProgress,
    required this.onStudio,
    this.onFinance,
    this.onWeekend,
  });

  final List<Drink> drinks;
  final bool adult;
  final int refresh;
  final VoidCallback onDaily, onProgress, onStudio;
  final VoidCallback? onFinance, onWeekend;

  @override
  State<MentiIdentityDashboard> createState() => _MentiIdentityDashboardState();
}

class _MentiIdentityDashboardState extends State<MentiIdentityDashboard> {
  late Future<_HomeSnapshot> _snapshot = _load();

  @override
  void initState() {
    super.initState();
    LifestyleLedger.revision.addListener(_refresh);
    MentiXpStore.changes.addListener(_refresh);
    RoomProgress.revision.addListener(_refresh);
  }

  @override
  void didUpdateWidget(MentiIdentityDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refresh != oldWidget.refresh) _snapshot = _load();
  }

  @override
  void dispose() {
    LifestyleLedger.revision.removeListener(_refresh);
    MentiXpStore.changes.removeListener(_refresh);
    RoomProgress.revision.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {
        _snapshot = _load();
      });
    }
  }

  Future<_HomeSnapshot> _load() async {
    final now = DateTime.now();
    final daily = await DailyMentiStore.load(now);
    final state = await MentiXpStore.load();
    final room = await RoomProgress.read();
    var ledger = const LifestyleLedger();
    int? actualSavings;
    var financeReady = false;
    Object? goal = daily['goal'];
    if (widget.adult) {
      try {
        ledger = await LifestyleLedger.read();
        financeReady = true;
      } on FormatException {
        // Keep the rest of the home available if the ledger needs recovery.
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        if (goal is! String || goal.trim().isEmpty) {
          goal = prefs.get(identityStarterGoalKey);
        }
        actualSavings = SavingsGoal.decode(prefs.get(savingsGoalsKey))
            .fold<int>(0, (total, goal) => total + goal.savedFt);
      } on FormatException {
        // A bad goal document does not erase the existing file or display zero.
      }
    }
    return _HomeSnapshot(
      now,
      state,
      daily['mood'],
      goal,
      room,
      ledger,
      financeReady,
      actualSavings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    final theme = Theme.of(context).textTheme;
    return FutureBuilder<_HomeSnapshot>(
      future: _snapshot,
      builder: (context, response) {
        final data = response.data;
        final now = data?.now ?? DateTime.now();
        final (_, weekStart, weekEnd) = ledgerWindow(now, LifeWindow.week);
        final amount = data?.ledger.total(widget.drinks, weekStart, weekEnd);
        final plan = data?.ledger.plans[MentiXpStore.weekKey(now)];
        final dateKey = MentiXpStore.dayKey(now);
        final done = data?.room.lastDay == dateKey;
        final mood = switch (data?.mood) {
          1 ||
          2 => hu ? 'Jól jöhet egy nyugodt perc' : 'A quiet moment might help',
          3 => hu ? 'Közepes' : 'So-so',
          4 || 5 => hu ? 'Jó hangulat' : 'Feeling good',
          _ => hu ? 'Közérzet: még nincs bejegyzés' : 'Mood: no check-in yet',
        };
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [MentiDesign.brandDeepViolet, MentiDesign.canvas],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MentiDesign.violet.withValues(alpha: .36),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hu ? 'Ma Mentivel' : 'Today with Menti',
                  style: theme.titleLarge?.copyWith(
                    color: MentiDesign.brandGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(mood),
                if (data != null) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    key: const ValueKey('identity-progress'),
                    onPressed: widget.onProgress,
                    icon: const Icon(Icons.workspace_premium_outlined),
                    label: Text(
                      '${s.evolutionLevel(data.xp.level)} · ${data.xp.xp} XP',
                    ),
                  ),
                  LinearProgressIndicator(
                    value: data.xp.progress,
                    semanticsLabel: s.evolutionLevel(data.xp.level),
                  ),
                  if (data.goal case final String goal
                      when goal.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        hu ? 'Mai cél: $goal' : 'Today’s goal: $goal',
                      ),
                    ),
                ],
                if (widget.adult &&
                    data != null &&
                    widget.onFinance != null) ...[
                  const Divider(height: 28),
                  if (data.financeReady && amount != null)
                    Text(
                      hu
                          ? 'Heti ismert kiadás · ${localeCurrency(amount.drinks + amount.other, s.localeName)}'
                          : 'Known weekly spending · ${localeCurrency(amount.drinks + amount.other, s.localeName)}',
                      style: theme.titleMedium,
                    ),
                  if (data.actualSavings case final int saved)
                    Text(
                      hu
                          ? 'Félretett pénz · ${localeCurrency(saved, s.localeName)}'
                          : 'Money set aside · ${localeCurrency(saved, s.localeName)}',
                    ),
                  if (plan != null && plan.goal.isNotEmpty)
                    Text(
                      hu
                          ? 'Hétvégi cél: ${plan.goal}'
                          : 'Weekend goal: ${plan.goal}',
                    ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('identity-daily-event'),
                      onPressed: widget.onDaily,
                      icon: Icon(done ? Icons.check : Icons.event_outlined),
                      label: Text(
                        done
                            ? (hu ? 'Mai esemény kész' : 'Today’s event done')
                            : (hu ? 'Napi esemény' : 'Daily event'),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('identity-open-studio'),
                      onPressed: widget.onStudio,
                      icon: const Icon(Icons.checkroom_outlined),
                      label: const Text('Menti Studio'),
                    ),
                    if (widget.onFinance case final VoidCallback open)
                      OutlinedButton.icon(
                        key: const ValueKey('identity-open-finance'),
                        onPressed: open,
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        label: Text(hu ? 'Menti Pénzügy' : 'Menti Finance'),
                      ),
                    if (widget.onWeekend case final VoidCallback open)
                      OutlinedButton.icon(
                        onPressed: open,
                        icon: const Icon(Icons.view_week_outlined),
                        label: Text(hu ? 'Hétvégi terv' : 'Weekend plan'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HomeSnapshot {
  const _HomeSnapshot(
    this.now,
    this.xp,
    this.mood,
    this.goal,
    this.room,
    this.ledger,
    this.financeReady,
    this.actualSavings,
  );
  final DateTime now;
  final MentiXpState xp;
  final Object? mood, goal;
  final RoomProgress room;
  final LifestyleLedger ledger;
  final bool financeReady;
  final int? actualSavings;
}
