import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'menti_companion.dart';
import 'menti_identity/menti_avatar_renderer.dart';
import 'menti_life_stage.dart';
import 'menti_motion.dart';
import 'menti_universe_sound.dart';
import 'menti_xp_store.dart';

const starRunRecordKey = 'mennyiment_star_run_record_v1';

enum _Difficulty {
  easy(.82, 1.30),
  normal(1, 1),
  hard(1.23, .84);

  const _Difficulty(this.speed, this.spacing);
  final double speed, spacing;

  String label(bool hu) => switch (this) {
    easy => hu ? 'Könnyű' : 'Easy',
    normal => hu ? 'Normál' : 'Normal',
    hard => hu ? 'Nehéz' : 'Hard',
  };
}

enum _ObjectType { star, cloud, meteor, comet }

class _FallingObject {
  _FallingObject(this.x, this.kind);
  final double x;
  final _ObjectType kind;
  double y = -.06;
}

class MentiStarRun extends StatefulWidget {
  const MentiStarRun({super.key});

  @override
  State<MentiStarRun> createState() => _MentiStarRunState();
}

class _MentiStarRunState extends State<MentiStarRun>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _roundSeconds = 25.0;
  final _objects = <_FallingObject>[];
  final _random = Random();
  final _frames = ValueNotifier<int>(0);
  late final Ticker _ticker;
  Duration? _previous;
  late DateTime _day;
  double _elapsed = 0, _spawn = 0, _target = .5, _x = .5, _impact = 0;
  int _score = 0, _best = 0, _wave = 0;
  bool _running = false, _paused = false, _ended = false, _saving = false;
  bool _saveFailed = false, _loading = true;
  _Difficulty _difficulty = _Difficulty.normal;
  VoidCallback? _sound;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_advance);
    WidgetsBinding.instance.addObserver(this);
    _readBest();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sound = UniverseSoundScope.chimeOf(context);
  }

  Future<void> _readBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final best = max(0, prefs.getInt(starRunRecordKey) ?? 0);
      if (mounted) setState(() => _best = best);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frames.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _running && !_paused) _pause();
  }

  void _start() {
    _ticker.stop();
    setState(() {
      _day = DateTime.now();
      _objects.clear();
      _previous = null;
      _elapsed = _impact = 0;
      _spawn = .18;
      _wave = _score = 0;
      _x = _target = .5;
      _paused = _ended = _saveFailed = false;
      _running = true;
    });
    _ticker.start();
  }

  void _pause() {
    _ticker.stop();
    setState(() => _paused = true);
  }

  void _resume() {
    _previous = null;
    setState(() => _paused = false);
    _ticker.start();
  }

  void _steer(double position) {
    if (_running && !_paused) _target = position.clamp(.13, .87);
  }

  void _advance(Duration now) {
    final previous = _previous;
    _previous = now;
    if (previous == null) return;
    final dt = ((now - previous).inMicroseconds / 1000000).clamp(0.0, .075);
    if (_elapsed + dt >= _roundSeconds) {
      _ticker.stop();
      setState(() {
        _elapsed = _roundSeconds;
        _ended = true;
        _running = false;
      });
      _saveBest();
      return;
    }
    final priorScore = _score;
    final previousSecond = _elapsed.ceil();
    _elapsed += dt;
    _spawn -= dt;
    _impact = max(0, _impact - dt * 2.5);
    _x += (_target - _x) * min(1, dt * 15);
    if (_spawn <= 0) {
      final lane = _random.nextInt(3);
      double laneX(int lane) => (lane + .5) / 3;
      _objects.add(_FallingObject(laneX(lane), _ObjectType.star));
      if (_wave > 1 && (_difficulty == _Difficulty.hard || _wave % 3 != 0)) {
        _objects.add(
          _FallingObject(
            laneX((lane + 1 + _random.nextInt(2)) % 3),
            _ObjectType.values[1 + _wave % 3],
          ),
        );
      }
      _wave++;
      _spawn = (1.12 - _elapsed * .015) * _difficulty.spacing;
    }
    _objects.removeWhere((object) {
      final prior = object.y;
      object.y += dt * (.36 + _elapsed * .009) * _difficulty.speed;
      if (prior < .81 && object.y >= .81 && (object.x - _x).abs() < .153) {
        if (object.kind == _ObjectType.star) {
          _score++;
          _impact = 1;
          _sound?.call();
        } else {
          _score = max(0, _score - 1);
        }
        return true;
      }
      return object.y > 1.1;
    });
    _frames.value++;
    if (_score != priorScore || previousSecond != _elapsed.ceil()) {
      setState(() {});
    }
  }

  Future<void> _saveBest() async {
    if (_saving || _score == 0) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final stored = prefs.getInt(starRunRecordKey) ?? 0;
      final best = max(stored, _score);
      if (best > stored && !await prefs.setInt(starRunRecordKey, best)) {
        throw StateError('Record write failed');
      }
      if (mounted) setState(() => _best = best);
      await MentiXpStore.completeStarRun(_day);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(BuildContext context, double height) {
    final ambientMotion = MentiMotionScope.animateOf(context);
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(
          builder: (context, box) {
            final portrait = (box.maxWidth * .27).clamp(66.0, 120.0);
            void steerAt(double x) => _steer(x / box.maxWidth);
            return GestureDetector(
              key: const ValueKey('star-run-field'),
              onTapDown: (event) => steerAt(event.localPosition.dx),
              onHorizontalDragUpdate: (event) =>
                  steerAt(event.localPosition.dx),
              child: ListenableBuilder(
                listenable: _frames,
                child: RepaintBoundary(
                  child: MentiCurrentAvatar(
                    size: portrait,
                    reaction: _ended ? 'personality' : null,
                    legacyChild: SizedBox(
                      width: portrait,
                      height: portrait * 1.25,
                    ),
                  ),
                ),
                builder: (context, character) => Stack(
                  fit: StackFit.expand,
                  children: [
                    const RepaintBoundary(child: LifeArt('observatory')),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xa20d1239),
                            Color(0x9b201637),
                            Color(0xe2140e2d),
                          ],
                        ),
                      ),
                    ),
                    CustomPaint(
                      painter: _RunLights(ambientMotion ? _elapsed : 0),
                    ),
                    for (final object in _objects)
                      Positioned(
                        left: box.maxWidth * object.x - 17,
                        top: box.maxHeight * object.y - 17,
                        child: Icon(
                          switch (object.kind) {
                            _ObjectType.star => Icons.star_rounded,
                            _ObjectType.cloud => Icons.cloud,
                            _ObjectType.meteor => Icons.bolt,
                            _ObjectType.comet => Icons.blur_on,
                          },
                          size: 34,
                          color: object.kind == _ObjectType.star
                              ? const Color(0xffffdb87)
                              : const Color(0xffdfbbff),
                          shadows: const [
                            Shadow(color: Color(0xaaffb05a), blurRadius: 16),
                          ],
                        ),
                      ),
                    Positioned(
                      left: box.maxWidth * _x - portrait / 2,
                      top: box.maxHeight * .81 - portrait * .85,
                      child: character!,
                    ),
                    if (_impact > 0 && ambientMotion)
                      Positioned(
                        left: box.maxWidth * _x + portrait / 3,
                        top: box.maxHeight * .77 - (1 - _impact) * 20,
                        child: Opacity(
                          opacity: _impact,
                          child: const Text(
                            '+1',
                            style: TextStyle(
                              color: Color(0xffffda84),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStrings(context);
    final hu = strings.localeName == 'hu';
    final seconds = (_roundSeconds - _elapsed).ceil();
    final status = hu
        ? '$_score pont · $_best rekord · $seconds mp'
        : '$_score points · $_best best · $seconds s';
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _steer(_target - .35),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _steer(_target + .35),
      },
      child: Focus(
        autofocus: true,
        child: PopScope(
          canPop: !_saving,
          child: Scaffold(
            appBar: AppBar(title: Text(hu ? 'Csillagfutam' : 'Star Run')),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 610),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final play = _running && !_paused;
                      final height = (box.maxHeight - (play ? 112 : 238)).clamp(
                        220.0,
                        660.0,
                      );
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                        children: [
                          Text(
                            status,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          _field(context, height),
                          const SizedBox(height: 8),
                          if (play)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton.filledTonal(
                                  tooltip: hu ? 'Balra' : 'Left',
                                  icon: const Icon(Icons.arrow_back),
                                  onPressed: () => _steer(_target - .35),
                                ),
                                IconButton(
                                  tooltip: hu ? 'Szünet' : 'Pause',
                                  icon: const Icon(Icons.pause),
                                  onPressed: _pause,
                                ),
                                IconButton.filledTonal(
                                  tooltip: hu ? 'Jobbra' : 'Right',
                                  icon: const Icon(Icons.arrow_forward),
                                  onPressed: () => _steer(_target + .35),
                                ),
                              ],
                            )
                          else ...[
                            if (!_running) ...[
                              Text(
                                _ended
                                    ? const LocalMentiCompanion().reply(
                                        _score > 0
                                            ? CompanionPrompt.celebrate
                                            : CompanionPrompt.encourage,
                                        language: strings.localeName,
                                      )
                                    : hu
                                    ? 'Érintsd meg a pályát, vagy húzd Mentit a csillagokhoz. Az akadályok egy pontot vonnak le.'
                                    : 'Tap the field or drag Menti towards the stars. Obstacles cost one point.',
                              ),
                              Wrap(
                                spacing: 6,
                                children: [
                                  for (final mode in _Difficulty.values)
                                    ChoiceChip(
                                      label: Text(mode.label(hu)),
                                      selected: _difficulty == mode,
                                      onSelected: _saving
                                          ? null
                                          : (_) => setState(
                                              () => _difficulty = mode,
                                            ),
                                    ),
                                ],
                              ),
                            ],
                            FilledButton(
                              key: const ValueKey('star-run-start'),
                              onPressed: _saving || _loading
                                  ? null
                                  : _paused
                                  ? _resume
                                  : _start,
                              child: Text(
                                _paused
                                    ? (hu ? 'Folytatás' : 'Resume')
                                    : _ended
                                    ? (hu ? 'Új menet' : 'Play again')
                                    : (hu ? 'Indulás' : 'Start'),
                              ),
                            ),
                            if (_paused)
                              OutlinedButton(
                                onPressed: _start,
                                child: Text(
                                  hu ? 'Menet újraindítása' : 'Restart run',
                                ),
                              ),
                          ],
                          if (_saveFailed)
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : _ended
                                  ? _saveBest
                                  : _readBest,
                              child: Text(strings.homeRetryProgress),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RunLights extends CustomPainter {
  const _RunLights(this.time);
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()..color = const Color(0x96a9bafe);
    for (var i = 0; i < 32; i++) {
      final speed = i.isEven ? 27 : 49;
      final x = ((i * 71) % 179) / 179;
      final y = ((i * 43 + time * speed) % size.height);
      canvas.drawCircle(Offset(x * size.width, y), i.isEven ? 1.5 : 2.3, glow);
    }
    final line = Paint()
      ..color = const Color(0x50b8a2f8)
      ..strokeWidth = 1;
    for (final divider in [1 / 3, 2 / 3]) {
      canvas.drawLine(
        Offset(size.width * (.32 + .36 * divider), 0),
        Offset(size.width * divider, size.height),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_RunLights oldDelegate) => time != oldDelegate.time;
}
