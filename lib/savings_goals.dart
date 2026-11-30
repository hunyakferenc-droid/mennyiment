import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'menti_goal_world.dart';
import 'menti_local_still.dart';
import 'savings_milestones.dart';

class SavingsDrink {
  final DateTime time;
  final double? priceFt;
  const SavingsDrink({required this.time, this.priceFt});
}

const savingsGoalsKey = 'mennyiment_savings_goals_v1';
const _covers = ['forest', 'observatory', 'home', 'map'];

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetFt,
    required this.savedFt,
    this.emoji = '🎯',
    this.cover,
    this.image,
    this.deadline,
    this.original = const {},
  });

  final String id, title, emoji;
  final int targetFt, savedFt;
  final String? cover, image, deadline;
  final Map<String, dynamic> original;

  SavingsGoal withSavings(int amount) => SavingsGoal(
    id: id,
    title: title,
    targetFt: targetFt,
    savedFt: amount,
    emoji: emoji,
    cover: cover,
    image: image,
    deadline: deadline,
    original: original,
  );

  Map<String, dynamic> toJson() => {
    ...original,
    'id': id,
    'title': title,
    'targetFt': targetFt,
    'savedFt': savedFt,
    'emoji': emoji,
    'cover': cover,
    'image': image,
    'deadline': deadline,
  };

  factory SavingsGoal.fromJson(Map<String, dynamic> value) {
    final id = value['id'];
    final name = value['title'];
    final target = value['targetFt'];
    final saved = value['savedFt'];
    final emoji = value['emoji'];
    final cover = value['cover'];
    final photo = value['image'];
    final deadline = value['deadline'];
    bool money(Object? n, int min) =>
        n is num && n.isFinite && n >= min && n <= 1000000000;
    if (id is! String ||
        name is! String ||
        name.isEmpty ||
        !money(target, 1) ||
        !money(saved, 0) ||
        (emoji != null && emoji is! String) ||
        (cover != null && !_covers.contains(cover)) ||
        (photo != null && (photo is! String || photo.length > 560000)) ||
        (deadline != null &&
            (deadline is! String ||
                deadline.length != 10 ||
                DateTime.tryParse(deadline)
                        ?.toIso8601String()
                        .startsWith(deadline) !=
                    true))) {
      throw const FormatException('Invalid savings goal');
    }
    if (photo is String) {
      final bytes = base64Decode(photo);
      if (bytes.length < 8 ||
          bytes[0] != 137 ||
          bytes[1] != 80 ||
          bytes[2] != 78 ||
          bytes[3] != 71) {
        throw const FormatException('Invalid goal photo');
      }
    }
    return SavingsGoal(
      id: id,
      title: name,
      targetFt: (target as num).toInt(),
      savedFt: (saved as num).toInt(),
      emoji: emoji as String? ?? '🎯',
      cover: cover as String?,
      image: photo as String?,
      deadline: deadline as String?,
      original: Map.unmodifiable(value),
    );
  }

  static List<SavingsGoal> decode(Object? raw) {
    if (raw == null) return [];
    if (raw is! String || raw.length > 7500000) {
      throw const FormatException('Invalid savings');
    }
    final list = jsonDecode(raw);
    if (list is! List) throw const FormatException('Invalid savings');
    final ids = <String>{};
    return [
      for (final item in list)
        if (item is Map<String, dynamic> &&
            item['id'] is String &&
            ids.add(item['id'] as String))
          SavingsGoal.fromJson(item)
        else
          throw const FormatException('Invalid goal or duplicate id'),
    ];
  }
}

class SavingsGoalsPage extends StatefulWidget {
  final List<SavingsDrink> drinks;
  const SavingsGoalsPage({super.key, required this.drinks});

  @override
  State<SavingsGoalsPage> createState() => _SavingsGoalsPageState();
}

class _SavingsGoalsPageState extends State<SavingsGoalsPage> {
  static const _baselineKey = 'mennyiment_savings_baseline_v1';
  List<SavingsGoal> _goals = [];
  String? _raw;
  int? _baseline;
  bool _loading = true, _blocked = false, _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(savingsGoalsKey);
      final goals = SavingsGoal.decode(raw);
      final baseline = prefs.getInt(_baselineKey);
      if (mounted) {
        setState(() {
          _raw = raw;
          _goals = goals;
          _baseline = baseline;
          _blocked = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _blocked = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _replace(List<SavingsGoal> next) async {
    if (_saving || _blocked) return;
    setState(() => _saving = true);
    try {
      final raw = jsonEncode(next.map((goal) => goal.toJson()).toList());
      if (raw.length > 7500000) {
        throw const FormatException('Savings photos exceed the storage budget');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (prefs.get(savingsGoalsKey) != _raw ||
          !await prefs.setString(savingsGoalsKey, raw)) {
        throw StateError('Savings write unconfirmed');
      }
      if (mounted) {
        setState(() {
          _raw = raw;
          _goals = next;
        });
      }
    } catch (_) {
      if (mounted) _warning();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _warning() => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(appStrings(context).uiSavingFailedPleaseTryAgain)),
  );

  Future<void> _edit([SavingsGoal? goal]) async {
    final next = await Navigator.of(context).push<SavingsGoal>(
      MaterialPageRoute(builder: (_) => _GoalEditor(initial: goal)),
    );
    if (!mounted || next == null) return;
    await _replace([
      for (final stored in _goals) stored.id == next.id ? next : stored,
      if (goal == null) next,
    ]);
  }

  Future<int?> _amount(String title, {int? initial, bool allowZero = false}) =>
      showDialog<int>(
        context: context,
        builder: (_) =>
            _AmountDialog(title: title, initial: initial, allowZero: allowZero),
      );

  Future<void> _money(SavingsGoal goal) async {
    final amount = await _amount(appStrings(context).uiMoneyActuallySetAside);
    if (!mounted || amount == null || goal.savedFt + amount > 1000000000) {
      return;
    }
    await _replace([
      for (final stored in _goals)
        stored.id == goal.id
            ? stored.withSavings(stored.savedFt + amount)
            : stored,
    ]);
  }

  Future<void> _editBaseline() async {
    final amount = await _amount(
      appStrings(context).uiPreviousAverageMonthlyDrinkSpending,
      initial: _baseline,
      allowZero: true,
    );
    if (!mounted || amount == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setInt(_baselineKey, amount)) {
        throw StateError('Baseline not saved');
      }
      if (mounted) setState(() => _baseline = amount);
    } catch (_) {
      if (mounted) _warning();
    }
  }

  Future<void> _delete(SavingsGoal goal) async {
    final s = appStrings(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.uiDeleteThisGoal),
        content: Text(s.uiDeleteSavingsGoal(goal.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.uiCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.uiDelete),
          ),
        ],
      ),
    );
    if (mounted && accepted == true) {
      await _replace(_goals.where((item) => item.id != goal.id).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    String ft(num value) => localeCurrency(value, s.localeName);
    final now = DateTime.now();
    final month = widget.drinks.where(
      (d) =>
          d.time.year == now.year &&
          d.time.month == now.month &&
          !d.time.isAfter(now),
    );
    final known = month.fold<double>(
      0,
      (sum, drink) => sum + (drink.priceFt ?? 0),
    );
    final missing = month.where((drink) => drink.priceFt == null).length;
    final days = DateTime(now.year, now.month + 1, 0).day;
    final baseline = _baseline;
    final estimated = baseline == null || missing > 0
        ? null
        : (baseline * now.day / days - known).clamp(0.0, double.infinity);

    return Scaffold(
      appBar: AppBar(title: Text(s.uiMySavingsGoals)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 690),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_blocked)
                      TextButton(
                        onPressed: _load,
                        child: Text(s.uiGoalsCouldNotBeLoaded),
                      ),
                    if (!_blocked) ...[
                      Text(
                        s.uiMoneyActuallySetAside2,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        s.uiTotalGoalSavings(
                          ft(_goals.fold(0, (sum, goal) => sum + goal.savedFt)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        key: const ValueKey('savings-new-goal'),
                        onPressed: _saving ? null : () => _edit(),
                        icon: const Icon(Icons.add),
                        label: Text(s.uiNewGoal),
                      ),
                      for (final goal in _goals)
                        Card(
                          clipBehavior: Clip.antiAlias,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (goal.image != null || goal.cover != null)
                                SizedBox(
                                  height: 126,
                                  child: _GoalCover(
                                    cover: goal.cover,
                                    photo: goal.image,
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading:
                                          goal.image == null &&
                                              goal.cover == null
                                          ? Text(goal.emoji)
                                          : null,
                                      title: Text(
                                        goal.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      subtitle: goal.deadline == null
                                          ? null
                                          : Text(
                                              MaterialLocalizations.of(
                                                context,
                                              ).formatMediumDate(
                                                DateTime.parse(goal.deadline!),
                                              ),
                                            ),
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (value) => value == 'edit'
                                            ? _edit(goal)
                                            : _delete(goal),
                                        enabled: !_saving,
                                        itemBuilder: (_) => [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text(
                                              hu ? 'Szerkesztés' : 'Edit',
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text(s.uiDelete),
                                          ),
                                        ],
                                      ),
                                    ),
                                    LinearProgressIndicator(
                                      value: (goal.savedFt / goal.targetFt)
                                          .clamp(0, 1)
                                          .toDouble(),
                                      minHeight: 9,
                                      borderRadius: BorderRadius.circular(6),
                                      semanticsLabel:
                                          s.uiMoneyActuallySetAside2,
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      '${ft(goal.savedFt)} / ${ft(goal.targetFt)}',
                                    ),
                                    MentiGoalMilestones(
                                      savedFt: goal.savedFt,
                                      targetFt: goal.targetFt,
                                    ),
                                    TextButton.icon(
                                      onPressed: _saving
                                          ? null
                                          : () => _money(goal),
                                      icon: const Icon(Icons.savings_outlined),
                                      label: Text(s.uiAddMoneySetAside),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ExpansionTile(
                        key: const ValueKey('savings-estimate'),
                        tilePadding: EdgeInsets.zero,
                        title: Text(s.uiEstimatedSavingsProratedMonth),
                        subtitle: Text(
                          estimated == null
                              ? s.uiCannotBeCalculated
                              : ft(estimated),
                        ),
                        children: [
                          Text(s.uiKnownMonthlySpending(ft(known))),
                          if (missing > 0)
                            Text(s.uiMissingSavingsPrices(missing.toString())),
                          Text(
                            s.uiTheEstimateComparesTheProratedPreviousMonthlyAverageWith,
                          ),
                          TextButton(
                            onPressed: _editBaseline,
                            child: Text(s.uiSetPreviousAverage),
                          ),
                        ],
                      ),
                      if (_goals.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MentiGoalWorldPage(
                                goals: [
                                  for (final goal in _goals)
                                    MentiWorldGoal(
                                      title: goal.title,
                                      emoji: goal.emoji,
                                      savedFt: goal.savedFt,
                                      targetFt: goal.targetFt,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.auto_awesome),
                          label: Text(s.uiOpenMentiSWorld),
                        ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

int? _forint(String input, {int minimum = 1}) {
  final parsed = int.tryParse(input.trim().replaceAll(RegExp(r'\s'), ''));
  return parsed != null && parsed >= minimum && parsed <= 1000000000
      ? parsed
      : null;
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    this.initial,
    required this.allowZero,
  });
  final String title;
  final int? initial;
  final bool allowZero;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _text = TextEditingController(text: widget.initial?.toString());
  bool _invalid = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = appStrings(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: s.uiAmountHuf,
          errorText: _invalid ? s.uiEnterAValidAmount : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.uiCancel),
        ),
        FilledButton(
          onPressed: () {
            final amount = _forint(
              _text.text,
              minimum: widget.allowZero ? 0 : 1,
            );
            if (amount == null) {
              setState(() => _invalid = true);
              return;
            }
            Navigator.pop(context, amount);
          },
          child: Text(s.uiSave),
        ),
      ],
    );
  }
}

class _GoalCover extends StatelessWidget {
  const _GoalCover({this.cover, this.photo});
  final String? cover, photo;

  @override
  Widget build(BuildContext context) {
    final image = photo;
    return image == null
        ? Image.asset(
            'assets/life/${cover ?? 'forest'}.webp',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          )
        : Image.memory(
            base64Decode(image),
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.image_not_supported_outlined)),
          );
  }
}

class _GoalEditor extends StatefulWidget {
  const _GoalEditor({this.initial});
  final SavingsGoal? initial;

  @override
  State<_GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends State<_GoalEditor> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _amount = TextEditingController(
    text: widget.initial?.targetFt.toString(),
  );
  late final _actual = TextEditingController(
    text: (widget.initial?.savedFt ?? 0).toString(),
  );
  late String? _cover = widget.initial == null
      ? _covers.first
      : widget.initial?.cover;
  late String? _photo = widget.initial?.image;
  late DateTime? _date = DateTime.tryParse(widget.initial?.deadline ?? '');
  bool _invalid = false, _badPhoto = false, _picking = false;

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _chooseImage() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _badPhoto = false;
    });
    try {
      final Uint8List? bytes = await pickLocalStill();
      if (mounted && bytes != null) {
        setState(() {
          _photo = base64Encode(bytes);
          _cover = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _badPhoto = true);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _submit() {
    final target = _forint(_amount.text);
    final actual = _forint(_actual.text, minimum: 0);
    final name = _title.text.trim();
    if (name.isEmpty || target == null || actual == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.pop(
      context,
      SavingsGoal(
        id:
            widget.initial?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: name,
        targetFt: target,
        savedFt: actual,
        cover: _cover,
        image: _photo,
        deadline: _date?.toIso8601String().substring(0, 10),
        emoji: widget.initial?.emoji ?? '🎯',
        original: widget.initial?.original ?? const {},
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _actual.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null
              ? s.uiNewSavingsGoal
              : (hu ? 'Cél szerkesztése' : 'Edit goal'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 570),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_cover != null || _photo != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 142,
                    child: _GoalCover(cover: _cover, photo: _photo),
                  ),
                ),
              Wrap(
                spacing: 8,
                children: [
                  for (final (index, cover) in _covers.indexed)
                    ChoiceChip(
                      label: Text(
                        (hu
                            ? ['Erdő', 'Csillagok', 'Otthon', 'Utazás']
                            : ['Woods', 'Stars', 'Home', 'Travel'])[index],
                      ),
                      selected: _cover == cover,
                      onSelected: (_) => setState(() {
                        _photo = null;
                        _cover = cover;
                      }),
                    ),
                ],
              ),
              TextButton.icon(
                onPressed: _picking ? null : _chooseImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(hu ? 'Saját kép választása' : 'Choose a photo'),
              ),
              if (_badPhoto)
                Text(
                  hu
                      ? 'A kép nem olvasható vagy túl nagy.'
                      : 'The image could not be read or is too large.',
                ),
              TextField(
                key: const ValueKey('savings-title'),
                controller: _title,
                maxLength: 40,
                decoration: InputDecoration(labelText: s.uiGoalName),
              ),
              TextField(
                key: const ValueKey('savings-target'),
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: s.uiTargetAmountHuf),
              ),
              TextField(
                controller: _actual,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.uiMoneyActuallySetAside,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(hu ? 'Határidő' : 'Target date'),
                subtitle: _date == null
                    ? null
                    : Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_date!),
                      ),
                onTap: _chooseDate,
                trailing: _date == null
                    ? null
                    : IconButton(
                        tooltip: hu ? 'Határidő törlése' : 'Remove date',
                        onPressed: () => setState(() => _date = null),
                        icon: const Icon(Icons.clear),
                      ),
              ),
              if (_invalid) Text(s.uiEnterAGoalNameAndAValidAmount),
              FilledButton(
                key: const ValueKey('savings-save-goal'),
                onPressed: _picking ? null : _submit,
                child: Text(s.uiSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
