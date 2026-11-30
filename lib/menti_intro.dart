import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_animation_player.dart';
import 'menti_identity/menti_avatar_renderer.dart';
import 'menti_experience_settings.dart';
import 'menti_ui.dart';
import 'menti_life_stage.dart';
import 'menti_motion.dart';
import 'menti_reaction_engine.dart';
import 'menti_universe_sound.dart';

/// Optional informational route. Opening, stepping and back navigation write nothing.
class MentiIntroPage extends StatefulWidget {
  const MentiIntroPage({super.key, this.settings});
  final MentiExperienceSettings? settings;
  @override
  State<MentiIntroPage> createState() => _MentiIntroPageState();
}

class _MentiIntroPageState extends State<MentiIntroPage>
    with SingleTickerProviderStateMixin {
  int _step = 0;
  bool _saving = false;
  bool _failed = false;
  bool _lamp = false;
  int _reaction = 0, _beats = 0;
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 330),
  );

  void _react() {
    final player = MentiAnimationScope.of(context)?.controller;
    setState(() => _reaction++);
    if (MentiMotionScope.animateOf(context)) _wave.forward(from: 0);
    player?.request(
      MentiLifeReaction.wink,
      token: 'intro-wink-$_reaction',
      manual: true,
    );
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  void _beat(int value) {
    if (value != _beats || _beats >= 3) return;
    setState(() => _beats++);
    UniverseSoundScope.cue(
      context,
      _beats == 3 ? ArcadeSound.clear : ArcadeSound.note(value),
    );
  }

  Future<void> _finish() async {
    if (_saving) return;
    final settings = widget.settings ?? MentiExperienceScope.of(context);
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = settings != null && await settings.markIntroSeen();
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    final titles = [
      s.experienceIntro1Title,
      s.experienceIntro2Title,
      s.experienceIntro3Title,
      s.experienceIntro4Title,
    ];
    final instructions = hu
        ? [
            'Koppints Mentire a köszönéshez.',
            'Próbáld ki a lámpát a szobában.',
            'Koppints a három jelre balról jobbra.',
            'Az otthonból nyílik a világ, a játékterem és a beszélgetés.',
          ]
        : [
            'Tap Menti to say hello.',
            'Try the lamp in the room.',
            'Tap the three symbols from left to right.',
            'Find the world, arcade and chat from home.',
          ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.textScalerOf(context).scale(20) > 26
            ? 104
            : kToolbarHeight,
        title: Text(
          s.experienceIntroTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            key: const ValueKey('intro-skip'),
            onPressed: _saving ? null : _finish,
            child: Text(s.experienceIntroSkip),
          ),
        ],
      ),
      body: MentiPageBody(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 188,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LifeArt(_step == 2 ? 'arcade' : 'home'),
                  if (_lamp && _step == 1)
                    const ColoredBox(color: Color(0x49ffbd60)),
                  Center(
                    child: AnimatedBuilder(
                      animation: _wave,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(
                          0,
                          -8 * (1 - (2 * _wave.value - 1).abs()),
                        ),
                        child: child,
                      ),
                      child: MentiCurrentAvatar(
                        size: 120,
                        onTap: _step == 0 ? _react : null,
                        reaction: _reaction > 0 ? 'personality' : null,
                        legacyChild: Image.asset(
                          'assets/images/menti_outfits/alap.png',
                          width: 100,
                          height: 100,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                  if (_step == 1)
                    Align(
                      alignment: const Alignment(-.80, -.1),
                      child: IconButton.filledTonal(
                        key: const ValueKey('intro-lamp'),
                        tooltip: hu ? 'Lámpa' : 'Lamp',
                        onPressed: () => setState(() => _lamp = !_lamp),
                        icon: Icon(
                          _lamp ? Icons.lightbulb : Icons.lightbulb_outline,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              s.experienceIntroStep(_step + 1, 4),
              key: const ValueKey('intro-step'),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            titles[_step],
            key: const ValueKey('intro-title'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text(instructions[_step]),
          if (_step == 0)
            TextButton.icon(
              key: const ValueKey('intro-reaction'),
              onPressed: _react,
              icon: const Icon(Icons.waving_hand),
              label: Text(
                _reaction == 0
                    ? (hu ? 'Szia, Menti!' : 'Hi, Menti!')
                    : (hu ? 'Menti visszaköszönt' : 'Menti said hello'),
              ),
            ),
          if (_step == 2)
            Wrap(
              spacing: 12,
              children: [
                for (final (index, symbol) in [
                  Icons.circle_outlined,
                  Icons.change_history,
                  Icons.square_outlined,
                ].indexed)
                  IconButton.filledTonal(
                    key: ValueKey('intro-beat-$index'),
                    onPressed: index == _beats ? () => _beat(index) : null,
                    tooltip: '${index + 1}',
                    icon: Icon(index < _beats ? Icons.check : symbol),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (_failed)
            MentiStatusMessage(message: s.experienceSaveError, isError: true),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (_step > 0)
                OutlinedButton(
                  key: const ValueKey('intro-previous'),
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                          if (_step > 0) _step--;
                        }),
                  child: Text(s.experienceIntroBack),
                ),
              FilledButton(
                key: const ValueKey('intro-next'),
                onPressed: _saving
                    ? null
                    : _step == 3
                    ? _finish
                    : () => setState(() {
                        if (_step < 3) _step++;
                      }),
                child: Text(
                  _step == 3 ? s.experienceIntroDone : s.experienceIntroNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
