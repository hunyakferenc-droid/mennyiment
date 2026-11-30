import 'menti_xp_store.dart';
import 'menti_universe_sound.dart';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'menti_companion.dart';
import 'menti_identity/menti_avatar_renderer.dart';
import 'menti_universe_scene.dart';

const starRunRecordKey = 'mennyiment_star_run_record_v1';

class _FallingObject {
  _FallingObject(this.lane, this.star);
  final int lane;
  final bool star;
  double y = -.08;
}

/// A 25-second offline run. Players steer the original portrait between lanes.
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
  late final Ticker _ticker;
  Duration? _previous;
  late DateTime _day;
  double _elapsed = 0, _spawn = 0;
  int _lane = 1, _score = 0, _best = 0, _wave = 0;
  bool _running = false, _paused = false, _ended = false, _saving = false;
  bool _saveFailed = false, _loading = true;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_advance);
    WidgetsBinding.instance.addObserver(this);
    _readBest();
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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _running && !_paused) _pause();
  }

  void _start() {
    setState(() {
      _day = DateTime.now();
      _objects.clear();
      _previous = null;
      _elapsed = 0;
      _spawn = .2;
      _wave = _score = 0;
      _lane = 1;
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

  void _steer(int lane) {
    if (_running && !_paused && lane != _lane) setState(() => _lane = lane);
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
    setState(() {
      _elapsed += dt;
      _spawn -= dt;
      if (_spawn <= 0) {
        final lane = _random.nextInt(3);
        _objects.add(_FallingObject(lane, true));
        if (_wave++ % 3 != 0) {
          _objects.add(
            _FallingObject((lane + 1 + _random.nextInt(2)) % 3, false),
          );
        }
        _spawn = 1.14 - _elapsed * .015;
      }
      _objects.removeWhere((object) {
        final previousY = object.y;
        object.y += dt * (.38 + _elapsed * .009);
        if (previousY < .80 && object.y >= .80 && object.lane == _lane) {
          _score = object.star ? _score + 1 : max(0, _score - 1);
          return true;
        }
        return object.y > 1.05;
      });
    });
    if (_score > priorScore) _sound?.call();
  }

  VoidCallback? _sound;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sound = UniverseSoundScope.chimeOf(context);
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
      final best = max(prefs.getInt(starRunRecordKey) ?? 0, _score);
      if (best > (prefs.getInt(starRunRecordKey) ?? 0) &&
          !await prefs.setInt(starRunRecordKey, best)) {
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

  @override
  Widget build(BuildContext context) {
    final strings = appStrings(context);
    final hu = strings.localeName == 'hu';
    final seconds = (_roundSeconds - _elapsed).ceil();
    final right = hu ? 'Jobbra' : 'Right';
    final left = hu ? 'Balra' : 'Left';
    final status = hu
        ? '$_score pont · $_best rekord · ${seconds} mp'
        : '$_score points · $_best best · $seconds s';
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _steer(max(0, _lane - 1)),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _steer(min(2, _lane + 1)),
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
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Text(
                        status,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 326,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final laneWidth = box.maxWidth / 3;
                              void steerAt(double x) =>
                                  _steer((x / laneWidth).floor().clamp(0, 2));
                              return GestureDetector(
                                key: const ValueKey('star-run-field'),
                                onTapDown: (event) =>
                                    steerAt(event.localPosition.dx),
                                onHorizontalDragUpdate: (event) =>
                                    steerAt(event.localPosition.dx),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    const CustomPaint(
                                      painter: UniverseBackdrop(
                                        UniversePlace.arcade,
                                      ),
                                    ),
                                    for (var i = 1; i < 3; i++)
                                      Positioned(
                                        left: laneWidth * i,
                                        top: 0,
                                        bottom: 0,
                                        child: const VerticalDivider(
                                          width: 1,
                                          color: Colors.white24,
                                        ),
                                      ),
                                    for (final object in _objects)
                                      Positioned(
                                        left:
                                            laneWidth * (object.lane + .5) - 14,
                                        top: box.maxHeight * object.y - 14,
                                        child: Icon(
                                          object.star
                                              ? Icons.star_rounded
                                              : Icons.cloud,
                                          size: 28,
                                          color: object.star
                                              ? const Color(0xffffcf73)
                                              : const Color(0xffba9de3),
                                        ),
                                      ),
                                    Positioned(
                                      left: laneWidth * (_lane + .5) - 34,
                                      top: box.maxHeight * .80 - 43,
                                      child: RepaintBoundary(
                                        child: MentiCurrentAvatar(
                                          size: 68,
                                          reaction: _ended
                                              ? 'personality'
                                              : null,
                                          legacyChild: const SizedBox(
                                            width: 68,
                                            height: 85,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!_running)
                        Text(
                          _ended
                              ? const LocalMentiCompanion().reply(
                                  _score > 0
                                      ? CompanionPrompt.celebrate
                                      : CompanionPrompt.encourage,
                                  language: strings.localeName,
                                )
                              : hu
                              ? 'Irányítsd Mentit a csillagokhoz húzással vagy a nyilakkal. Kerüld a felhőket.'
                              : 'Drag or use the arrows to guide Menti to the stars. Avoid the clouds.',
                        ),
                      if (_running && !_paused)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton.filledTonal(
                              tooltip: left,
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => _steer(max(0, _lane - 1)),
                            ),
                            IconButton(
                              tooltip: hu ? 'Szünet' : 'Pause',
                              icon: const Icon(Icons.pause),
                              onPressed: _pause,
                            ),
                            IconButton.filledTonal(
                              tooltip: right,
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: () => _steer(min(2, _lane + 1)),
                            ),
                          ],
                        )
                      else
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
