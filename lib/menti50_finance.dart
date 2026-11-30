import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'drink_journal.dart';
import 'menti_life_stage.dart';
import 'menti_life_dialogue.dart';
import 'menti50_dialogue.dart';
import 'menti_universe.dart';
import 'menti_xp_store.dart';

enum LifeWindow { day, week, month }

(DateTime, DateTime, DateTime) ledgerWindow(DateTime now, LifeWindow range) {
  final today = DateTime(now.year, now.month, now.day);
  final monday = MentiXpStore.weekStart(now);
  return switch (range) {
    LifeWindow.day => (
      DateTime(now.year, now.month, now.day - 1),
      today,
      DateTime(now.year, now.month, now.day + 1),
    ),
    LifeWindow.week => (
      DateTime(monday.year, monday.month, monday.day - 7),
      monday,
      MentiXpStore.weekEnd(now),
    ),
    LifeWindow.month => (
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1),
    ),
  };
}

class OtherExpense {
  const OtherExpense(this.id, this.title, this.amount, this.day);
  final String id, title;
  final int amount;
  final DateTime day;

  Map<String, Object> json() => {
    'id': id,
    'title': title,
    'amount': amount,
    'day': MentiXpStore.dayKey(day),
  };

  factory OtherExpense.decode(Object? raw) {
    if (raw is! Map ||
        raw['id'] is! String ||
        raw['title'] is! String ||
        (raw['title'] as String).trim().isEmpty ||
        (raw['title'] as String).length > 160 ||
        raw['amount'] is! int ||
        (raw['amount'] as int) <= 0 ||
        (raw['amount'] as int) > 1000000000) {
      throw const FormatException('Invalid expense');
    }
    return OtherExpense(
      raw['id'],
      raw['title'],
      raw['amount'],
      _date(raw['day']),
    );
  }
}

DateTime _date(Object? value) {
  final day = value is String ? DateTime.tryParse(value) : null;
  if (day == null || MentiXpStore.dayKey(day) != value) {
    throw const FormatException('Invalid date');
  }
  return day;
}

class WeekendPlan {
  const WeekendPlan({this.limit, this.goal = ''});
  final int? limit;
  final String goal;

  Map<String, Object?> json() => {'limit': limit, 'goal': goal};

  factory WeekendPlan.decode(Object? raw) {
    if (raw is! Map ||
        raw['goal'] is! String ||
        (raw['goal'] as String).length > 240) {
      throw const FormatException('Invalid weekend plan');
    }
    final limit = raw['limit'];
    if (limit != null && (limit is! int || limit < 0 || limit > 1000000000)) {
      throw const FormatException('Invalid spending limit');
    }
    return WeekendPlan(limit: limit as int?, goal: raw['goal']);
  }
}

class LifestyleLedger {
  const LifestyleLedger({this.entries = const [], this.plans = const {}});
  static const key = 'mennyiment_identity_ledger_v1';
  static final revision = ValueNotifier<int>(0);
  static Future<void> _queue = Future<void>.value();
  final List<OtherExpense> entries;
  final Map<String, WeekendPlan> plans;

  factory LifestyleLedger.decode(Object? raw) {
    if (raw == null) return const LifestyleLedger();
    if (raw is! String) throw const FormatException('Invalid ledger');
    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic> ||
        json['v'] != 1 ||
        json['entries'] is! List ||
        json['plans'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid ledger');
    }
    final entries = (json['entries'] as List).map(OtherExpense.decode).toList();
    if (entries.map((item) => item.id).toSet().length != entries.length) {
      throw const FormatException('Duplicate expense');
    }
    final plans = <String, WeekendPlan>{};
    for (final item in (json['plans'] as Map<String, dynamic>).entries) {
      if (_date(item.key).weekday != DateTime.monday) {
        throw const FormatException('Invalid week');
      }
      plans[item.key] = WeekendPlan.decode(item.value);
    }
    return LifestyleLedger(
      entries: List.unmodifiable(entries),
      plans: Map.unmodifiable(plans),
    );
  }

  String encode() => jsonEncode({
    'v': 1,
    'entries': entries.map((item) => item.json()).toList(),
    'plans': {for (final item in plans.entries) item.key: item.value.json()},
  });

  static Future<LifestyleLedger> read() async =>
      LifestyleLedger.decode((await SharedPreferences.getInstance()).get(key));

  static Future<LifestyleLedger> change(
    LifestyleLedger Function(LifestyleLedger) edit,
  ) {
    final write = _queue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (prefs.containsKey('__mennyiment_restore_rollback_v1')) {
        throw StateError('Restore is active');
      }
      final next = edit(LifestyleLedger.decode(prefs.get(key)));
      final raw = next.encode();
      LifestyleLedger.decode(raw);
      if (!await prefs.setString(key, raw)) {
        await prefs.reload();
        throw StateError('Ledger write failed');
      }
      revision.value++;
      return next;
    });
    _queue = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }

  static bool contains(DateTime start, DateTime end, DateTime t) {
    final local = t.toLocal();
    return !local.isBefore(start) && local.isBefore(end);
  }

  ({double drinks, int other, int missing}) total(
    Iterable<Drink> drinks,
    DateTime start,
    DateTime end,
  ) {
    final relevant = drinks.where((drink) => contains(start, end, drink.time));
    return (
      drinks: relevant.fold<double>(
        0,
        (total, drink) => total + (drink.priceFt ?? 0),
      ),
      other: entries
          .where((item) => contains(start, end, item.day))
          .fold<int>(0, (total, item) => total + item.amount),
      missing: relevant.where((drink) => drink.priceFt == null).length,
    );
  }
}

class MentiFinance50 extends StatefulWidget {
  const MentiFinance50({
    super.key,
    required this.drinks,
    this.addFirst = false,
    this.weekend = false,
    this.onCheckIn,
    this.onSavings,
    this.onGoals,
    this.onStories,
  });
  final List<Drink> drinks;
  final bool addFirst, weekend;
  final VoidCallback? onCheckIn, onSavings, onGoals, onStories;

  @override
  State<MentiFinance50> createState() => _MentiFinance50State();
}

class _MentiFinance50State extends State<MentiFinance50> {
  LifestyleLedger? _data;
  late final _weekendReplies = _loadReplies();

  Future<(IdentityDialogue, LifeTone)?> _loadReplies() async {
    try {
      return (await IdentityDialogue.load(), (await LifeProfile.read()).tone);
    } catch (_) {
      return null;
    }
  }

  final _lines = <(IdentityMoment, bool), String>{};
  late int _weekDay = switch (DateTime.now().weekday) {
    DateTime.saturday => 1,
    DateTime.sunday => 2,
    _ => 0,
  };
  LifeWindow _range = LifeWindow.week;
  bool _saving = false, _error = false;
  final _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.addFirst) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _expense();
      });
    }
  }

  Future<void> _load() async {
    try {
      final next = await LifestyleLedger.read();
      if (mounted) {
        setState(() {
          _data = next;
          _error = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  Future<bool> _change(LifestyleLedger Function(LifestyleLedger) edit) async {
    if (_saving) return false;
    setState(() {
      _saving = true;
      _error = false;
    });
    try {
      final next = await LifestyleLedger.change(edit);
      if (mounted) setState(() => _data = next);
      return true;
    } catch (_) {
      if (mounted) setState(() => _error = true);
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _expense([OtherExpense? current]) async {
    final result = await showDialog<OtherExpense>(
      context: context,
      builder: (_) => _LedgerDialog(expense: current),
    );
    if (result == null || !mounted) return;
    final saved = await _change(
      (old) => LifestyleLedger(
        entries: [
          for (final entry in old.entries)
            if (entry.id != result.id) entry,
          result,
        ],
        plans: old.plans,
      ),
    );
    if (saved && mounted && current == null) {
      try {
        await MentiXpStore.completePositiveDay(
          PositiveLifeAction.expense,
          _now,
        );
      } catch (_) {
        /* The expense remains saved even if the separate reward fails. */
      }
    }
  }

  Future<void> _plan(WeekendPlan? current, String key) async {
    final next = await showDialog<WeekendPlan>(
      context: context,
      builder: (_) => _LedgerDialog(plan: current ?? const WeekendPlan()),
    );
    if (mounted && next != null) {
      await _change(
        (old) => LifestyleLedger(
          entries: old.entries,
          plans: {...old.plans, key: next},
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final data = _data;
    final (previous, start, end) = ledgerWindow(_now, _range);
    final totals = data?.total(widget.drinks, start, end);
    final before = data?.total(widget.drinks, previous, start);
    final week = MentiXpStore.weekKey(_now);
    final plan = data?.plans[week];
    final monday = MentiXpStore.weekStart(_now);
    final friday = DateTime(monday.year, monday.month, monday.day + 4);
    final saturday = DateTime(monday.year, monday.month, monday.day + 5);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final nextMonday = MentiXpStore.weekEnd(_now);
    final fridayTotal = data?.total(widget.drinks, friday, saturday);
    final weekendTotal = data?.total(widget.drinks, friday, nextMonday);
    final fullWeek = data?.total(widget.drinks, monday, nextMonday);
    String cash(num value) => localeCurrency(value, hu ? 'hu' : 'en');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.weekend
              ? (hu ? 'Hétvégi ritmus' : 'Weekend rhythm')
              : (hu ? 'Menti Pénzügy' : 'Menti Finance'),
        ),
      ),
      body: UniversePage(
        children: [
          if (_error)
            TextButton(
              onPressed: _load,
              child: Text(
                hu
                    ? 'Az adatok betöltése vagy mentése sikertelen. Újrapróbálás'
                    : 'Could not load or save. Retry',
              ),
            ),
          if (data == null && !_error)
            const Center(child: CircularProgressIndicator()),
          if (data != null && !widget.weekend) ...[
            Wrap(
              spacing: 8,
              children: [
                for (final mode in LifeWindow.values)
                  ChoiceChip(
                    label: Text(
                      (hu
                          ? ['Nap', 'Hét', 'Hónap']
                          : ['Day', 'Week', 'Month'])[mode.index],
                    ),
                    selected: mode == _range,
                    onSelected: (_) => setState(() => _range = mode),
                  ),
              ],
            ),
            if (totals != null && before != null)
              _MoneyPanel(
                label: hu ? 'Ismert költés' : 'Known spending',
                value: cash(totals.drinks + totals.other),
                detail: hu
                    ? 'Italok ${cash(totals.drinks)} · Egyéb ${cash(totals.other)}'
                    : 'Drinks ${cash(totals.drinks)} · Other ${cash(totals.other)}',
                previous: hu
                    ? 'Előző időszak ${cash(before.drinks + before.other)}'
                    : 'Previous period ${cash(before.drinks + before.other)}',
              ),
            if ((totals?.missing ?? 0) > 0)
              Text(
                hu
                    ? '${totals!.missing} italbejegyzéshez hiányzik az ár.'
                    : '${totals!.missing} drink entries have no price.',
              ),
            FilledButton.icon(
              key: const ValueKey('identity-add-expense'),
              onPressed: _saving ? null : () => _expense(),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(hu ? 'Kiadás rögzítése' : 'Log an expense'),
            ),
            for (final item in data.entries.reversed.where(
              (item) => LifestyleLedger.contains(start, end, item.day),
            ))
              ListTile(
                title: Text(item.title),
                subtitle: Text(
                  MaterialLocalizations.of(context).formatMediumDate(item.day),
                ),
                trailing: Text(cash(item.amount)),
                onTap: _saving ? null : () => _expense(item),
              ),
            UniverseAction(
              icon: Icons.savings_outlined,
              title: hu ? 'Megtakarítási célok' : 'Savings goals',
              onTap: widget.onSavings,
            ),
          ],
          if (data != null && widget.weekend) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: const SizedBox(height: 190, child: LifeArt('home')),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final (index, day)
                    in (hu
                            ? ['Péntek', 'Szombat', 'Vasárnap']
                            : ['Friday', 'Saturday', 'Sunday'])
                        .indexed)
                  ChoiceChip(
                    label: Text(day),
                    selected: _weekDay == index,
                    onSelected: (_) => setState(() => _weekDay = index),
                  ),
              ],
            ),
            FutureBuilder(
              future: _weekendReplies,
              builder: (context, response) {
                final replies = response.data;
                if (replies == null) return const SizedBox.shrink();
                final (dialogue, tone) = replies;
                final moment = [
                  IdentityMoment.friday,
                  IdentityMoment.morningAfter,
                  IdentityMoment.weekend,
                ][_weekDay];
                return Text(
                  _lines.putIfAbsent((
                    moment,
                    hu,
                  ), () => dialogue.line(moment, tone, hu)),
                );
              },
            ),
            if (_weekDay == 0) ...[
              _MoneyPanel(
                label: hu ? 'Hétvégi terv' : 'Weekend plan',
                value: plan?.limit == null
                    ? (hu ? 'Választható keret' : 'Optional budget')
                    : cash(plan!.limit!),
                detail: plan?.goal.isNotEmpty == true
                    ? plan!.goal
                    : (hu
                          ? 'Mit szeretnél ettől a hétvégétől?'
                          : 'What would you like from this weekend?'),
              ),
              FilledButton(
                onPressed: _saving ? null : () => _plan(plan, week),
                child: Text(hu ? 'Terv szerkesztése' : 'Edit plan'),
              ),
            ],
            if (_weekDay == 1) ...[
              _MoneyPanel(
                label: hu ? 'Pénteki ismert költés' : 'Known Friday spending',
                value: cash(
                  (fridayTotal?.drinks ?? 0) + (fridayTotal?.other ?? 0),
                ),
                detail: hu
                    ? 'A pénteki feljegyzések összesítése.'
                    : 'Summary of your Friday entries.',
              ),
              UniverseAction(
                icon: Icons.favorite_border,
                title: hu ? 'Közérzet rögzítése' : 'Check in',
                onTap: widget.onCheckIn,
              ),
            ],
            if (_weekDay == 2) ...[
              _MoneyPanel(
                label: hu ? 'Hétvégi ismert költés' : 'Known weekend spending',
                value: cash(
                  (weekendTotal?.drinks ?? 0) + (weekendTotal?.other ?? 0),
                ),
                detail: plan?.limit == null
                    ? (hu ? 'Péntektől vasárnapig' : 'Friday to Sunday')
                    : (hu
                          ? 'Tervezett keret ${cash(plan!.limit!)}'
                          : 'Planned budget ${cash(plan!.limit!)}'),
                previous: MaterialLocalizations.of(context)
                    .formatMediumDate(sunday),
              ),
              Text(
                hu
                    ? 'Teljes heti ismert költés · ${cash((fullWeek?.drinks ?? 0) + (fullWeek?.other ?? 0))}'
                    : 'Known spending this week · ${cash((fullWeek?.drinks ?? 0) + (fullWeek?.other ?? 0))}',
              ),
              UniverseAction(
                icon: Icons.savings_outlined,
                title: hu ? 'Megtakarítások' : 'Savings',
                onTap: widget.onSavings,
              ),
              UniverseAction(
                icon: Icons.flag_outlined,
                title: hu ? 'Következő heti célok' : 'Next week’s goals',
                onTap: widget.onGoals,
              ),
              UniverseAction(
                icon: Icons.auto_stories_outlined,
                title: hu ? 'Hétvégi történet' : 'Weekend story',
                onTap: widget.onStories,
              ),
              OutlinedButton(
                onPressed: _saving
                    ? null
                    : () {
                        final upcoming = MentiXpStore.weekKey(nextMonday);
                        _plan(data.plans[upcoming], upcoming);
                      },
                child: Text(
                  hu ? 'Következő hétvége tervezése' : 'Plan next weekend',
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MoneyPanel extends StatelessWidget {
  const _MoneyPanel({
    required this.label,
    required this.value,
    required this.detail,
    this.previous,
  });
  final String label, value, detail;
  final String? previous;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xff362050), Color(0xff21172e)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xff70517e)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: const Color(0xffffca88)),
          ),
          const SizedBox(height: 6),
          Text(detail),
          if (previous != null)
            Text(previous!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}

class _LedgerDialog extends StatefulWidget {
  const _LedgerDialog({this.expense, this.plan});
  final OtherExpense? expense;
  final WeekendPlan? plan;

  @override
  State<_LedgerDialog> createState() => _LedgerDialogState();
}

class _LedgerDialogState extends State<_LedgerDialog> {
  late final _name = TextEditingController(
    text: widget.plan?.goal ?? widget.expense?.title,
  );
  late final _amount = TextEditingController(
    text: (widget.plan?.limit ?? widget.expense?.amount)?.toString(),
  );
  late DateTime _day = widget.expense?.day ?? DateTime.now();
  bool _invalid = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final planning = widget.plan != null;
    return AlertDialog(
      title: Text(
        planning
            ? (hu ? 'Hétvégi terv' : 'Weekend plan')
            : (hu ? 'Egyéb kiadás' : 'Other expense'),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('identity-expense-name'),
              controller: _name,
              maxLength: planning ? 80 : 40,
              decoration: InputDecoration(
                labelText: planning
                    ? (hu ? 'Saját cél' : 'Personal goal')
                    : (hu ? 'Megnevezés' : 'Description'),
              ),
            ),
            TextField(
              key: const ValueKey('identity-expense-amount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: planning
                    ? (hu ? 'Tervezett keret (Ft)' : 'Planned budget (HUF)')
                    : (hu ? 'Összeg (Ft)' : 'Amount (HUF)'),
              ),
            ),
            if (!planning)
              TextButton.icon(
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  MaterialLocalizations.of(context).formatMediumDate(_day),
                ),
                onPressed: () async {
                  final day = await showDatePicker(
                    context: context,
                    initialDate: _day,
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (mounted && day != null) setState(() => _day = day);
                },
              ),
            if (_invalid)
              Text(
                hu
                    ? 'Ellenőrizd a nevet és az összeget.'
                    : 'Check the description and amount.',
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(hu ? 'Mégse' : 'Cancel'),
        ),
        FilledButton(
          key: const ValueKey('identity-expense-save'),
          onPressed: () {
            final text = _name.text.trim();
            final amountText = _amount.text.trim();
            final amount = int.tryParse(amountText);
            if ((!planning &&
                    (text.isEmpty || amount == null || amount == 0)) ||
                (amountText.isNotEmpty &&
                    (amount == null || amount < 0 || amount > 1000000000))) {
              setState(() => _invalid = true);
              return;
            }
            Navigator.pop(
              context,
              planning
                  ? WeekendPlan(limit: amount, goal: text)
                  : OtherExpense(
                      widget.expense?.id ??
                          DateTime.now().microsecondsSinceEpoch.toString(),
                      text,
                      amount!,
                      _day,
                    ),
            );
          },
          child: Text(hu ? 'Mentés' : 'Save'),
        ),
      ],
    );
  }
}
