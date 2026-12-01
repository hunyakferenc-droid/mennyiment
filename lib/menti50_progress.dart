import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_design.dart';
import 'menti_universe.dart';
import 'menti_xp_store.dart';

const identityBadges = <(int, String, String)>[
  (10, 'Első lépés', 'First step'),
  (25, 'Apró lendület', 'Small momentum'),
  (50, 'Nyitott ajtó', 'Open door'),
  (75, 'Egyensúly', 'Balance'),
  (100, 'Saját ritmus', 'Own rhythm'),
  (150, 'Tiszta lap', 'Fresh page'),
  (200, 'Biztos alap', 'Solid footing'),
  (250, 'Kíváncsiság', 'Curiosity'),
  (300, 'Jó irány', 'Right direction'),
  (350, 'Nyugodt erő', 'Quiet strength'),
  (400, 'Látható haladás', 'Visible progress'),
  (450, 'Útjelző', 'Signpost'),
  (500, 'Tíz emelet', 'Ten storeys'),
  (550, 'Új nézőpont', 'New perspective'),
  (600, 'Kitartás', 'Steadiness'),
  (675, 'Tágasabb világ', 'Wider world'),
  (750, 'Középtáv', 'Middle distance'),
  (825, 'Fókusz', 'Focus'),
  (900, 'A saját utamon', 'My own way'),
  (975, 'Szabad este', 'Evening off'),
  (1050, 'Tiszta kilátás', 'Clear outlook'),
  (1150, 'Iránytű', 'Compass'),
  (1250, 'Nagy levegő', 'Deep breath'),
  (1350, 'Arany horizont', 'Golden horizon'),
  (1450, 'Harmincadik állomás', 'Thirtieth stop'),
];

class MentiIdentityProgressPage extends StatefulWidget {
  const MentiIdentityProgressPage({super.key});

  @override
  State<MentiIdentityProgressPage> createState() =>
      _MentiIdentityProgressPageState();
}

class _MentiIdentityProgressPageState extends State<MentiIdentityProgressPage> {
  late Future<MentiXpState> _state = MentiXpStore.load();

  @override
  Widget build(BuildContext context) {
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    return Scaffold(
      appBar: AppBar(
        title: Text(hu ? 'Szintek és jelvények' : 'Levels and badges'),
      ),
      body: FutureBuilder(
        future: _state,
        builder: (context, response) {
          if (response.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _state = MentiXpStore.load();
                }),
                child: Text(s.homeRetryProgress),
              ),
            );
          }
          final xp = response.data;
          if (xp == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final earned = identityBadges
              .where((badge) => xp.xp >= badge.$1)
              .length;
          return UniversePage(
            children: [
              Text(
                '${s.evolutionLevel(xp.level)} · ${xp.xp} XP',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              LinearProgressIndicator(value: xp.progress),
              Text(
                hu
                    ? '50 XP szintenként · $earned / 25 jelvény'
                    : '50 XP per level · $earned / 25 badges',
              ),
              Text(
                hu
                    ? 'A közérzeti bejelentkezés, a heti kihívások, az egyéb kiadások, a történetek és a minijátékok adnak XP-t. Egy tevékenységért naponta egyszer jár XP, a heti kihívásokért hetente egyszer.'
                    : 'Earn XP for wellness check-ins, weekly challenges, other expenses, stories and mini-games. Each activity awards XP once per day, and weekly challenges once per week.',
              ),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  hu ? '30 szint és feloldások' : '30 levels and unlocks',
                ),
                children: [
                  for (var level = 1; level <= 30; level++)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        level <= xp.level
                            ? Icons.check_circle_outline
                            : Icons.lock_outline,
                        color: level <= xp.level ? MentiDesign.brandGold : null,
                      ),
                      title: Text(s.evolutionLevel(level)),
                      trailing: Text('${(level - 1) * 50} XP'),
                    ),
                ],
              ),
              for (final (minimum, nameHu, nameEn) in identityBadges)
                ListTile(
                  dense: true,
                  leading: Icon(
                    xp.xp >= minimum
                        ? Icons.verified_outlined
                        : Icons.lock_outline,
                    color: xp.xp >= minimum ? MentiDesign.brandGold : null,
                  ),
                  title: Text(hu ? nameHu : nameEn),
                  trailing: Text('$minimum XP'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class IdentityXpButton extends StatefulWidget {
  const IdentityXpButton({super.key, required this.action});
  final PositiveLifeAction action;

  @override
  State<IdentityXpButton> createState() => _IdentityXpButtonState();
}

class _IdentityXpButtonState extends State<IdentityXpButton> {
  bool _saving = false, _claimed = false, _error = false;

  Future<void> _claim() async {
    setState(() {
      _saving = true;
      _error = false;
    });
    try {
      await MentiXpStore.completePositiveDay(widget.action, DateTime.now());
      if (mounted) setState(() => _claimed = true);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    return TextButton.icon(
      onPressed: _claimed || _saving ? null : _claim,
      icon: Icon(_claimed ? Icons.check : Icons.star_border),
      label: Text(
        _claimed
            ? (hu ? 'A mai játék XP rögzítve' : 'Today’s game XP recorded')
            : _error
            ? (hu ? 'Újrapróbálás' : 'Retry')
            : (hu ? 'Játék XP átvétele' : 'Claim game XP'),
      ),
    );
  }
}
