import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_life_complete.dart';
import 'menti_life_media_preview.dart';
import 'menti_motion.dart';
import 'menti_universe.dart' show UniversePage;
import 'menti_universe_scene.dart';

enum LifeDaylight {
  morning,
  day,
  evening,
  night;

  static LifeDaylight at(DateTime now) => switch (now.hour) {
    >= 6 && < 10 => morning,
    >= 10 && < 18 => day,
    >= 18 && < 22 => evening,
    _ => night,
  };

  String text(bool hu) => switch (this) {
    morning => hu ? 'Reggel' : 'Morning',
    day => hu ? 'Napközben' : 'Daytime',
    evening => hu ? 'Este' : 'Evening',
    night => hu ? 'Éjszaka' : 'Night',
  };
}

class LifeHotspot {
  const LifeHotspot(this.id, this.position, this.icon, this.label, this.run);
  final String id;
  final Alignment position;
  final IconData icon;
  final String label;
  final VoidCallback run;
}

class LifeStage extends StatefulWidget {
  const LifeStage({
    super.key,
    required this.place,
    required this.light,
    required this.character,
    required this.onTalk,
    required this.dialogue,
    required this.activity,
    required this.hotspots,
    this.lamp = false,
    this.decorated = false,
  });
  final UniversePlace place;
  final LifeDaylight light;
  final Widget character;
  final VoidCallback onTalk;
  final String dialogue;
  final int activity;
  final List<LifeHotspot> hotspots;
  final bool lamp, decorated;

  @override
  State<LifeStage> createState() => _LifeStageState();
}

class _LifeStageState extends State<LifeStage>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Timer? _idle;
  bool _motion = false;
  Map<RoomSlot, RoomDecor> _decor = const {};

  @override
  void initState() {
    super.initState();
    if (widget.place == UniversePlace.home) {
      RoomProgress.revision.addListener(_readDecor);
      _readDecor();
    }
  }

  Future<void> _readDecor() async {
    try {
      final room = await RoomProgress.read();
      if (mounted) setState(() => _decor = room.decor);
    } on FormatException {
      // The base room remains usable if local decoration data is corrupt.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = MentiMotionScope.animateOf(context);
    if (motion == _motion) return;
    _motion = motion;
    _idle?.cancel();
    if (!motion) {
      _pulse.reset();
      return;
    }
    _scheduleIdle();
  }

  void _scheduleIdle() {
    _idle?.cancel();
    if (!_motion || !widget.light.allowsIdleMotion) return;
    _idle = Timer.periodic(Duration(seconds: widget.light.idleSeconds), (_) {
      if (mounted && (ModalRoute.isCurrentOf(context) ?? true)) {
        _pulse.forward(from: 0);
      }
    });
  }

  @override
  void didUpdateWidget(LifeStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.light != oldWidget.light) _scheduleIdle();
    if (_motion && widget.activity != oldWidget.activity) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    RoomProgress.revision.removeListener(_readDecor);
    _idle?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _objectList() {
    final hu = appStrings(context).localeName == 'hu';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                hu ? 'A helyszín tárgyai' : 'Objects around you',
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            for (final item in widget.hotspots)
              ListTile(
                leading: Icon(item.icon),
                title: Text(item.label),
                onTap: () {
                  Navigator.pop(sheet);
                  item.run();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final home = widget.place == UniversePlace.home;
    final height = (MediaQuery.sizeOf(context).height * (home ? .55 : .40))
        .clamp(home ? 342.0 : 270.0, home ? 590.0 : 460.0);
    final light = switch (widget.light) {
      LifeDaylight.morning => const Color(0x20ffc59c),
      LifeDaylight.day => const Color(0x0affefcc),
      LifeDaylight.evening => const Color(0x26bb6349),
      LifeDaylight.night => const Color(0x48303e9d),
    };
    final character = Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      label: hu ? 'Menti megszólítása' : 'Talk to Menti',
      onTap: widget.onTalk,
      child: GestureDetector(
        key: const ValueKey('universe-character-tap'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTalk,
        child: AnimatedBuilder(
          animation: _pulse,
          child: widget.character,
          builder: (_, child) => Transform.translate(
            offset: Offset(0, -4 * math.sin(_pulse.value * math.pi)),
            child: child,
          ),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(27),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LifeArt(widget.place.name),
                if (home)
                  AnimatedContainer(
                    duration: _motion
                        ? const Duration(milliseconds: 450)
                        : Duration.zero,
                    decoration: BoxDecoration(
                      color: light,
                      gradient: widget.lamp
                          ? const RadialGradient(
                              center: Alignment(-.55, -.28),
                              radius: .8,
                              colors: [Color(0x65ffc769), Color(0x00ffc769)],
                            )
                          : null,
                    ),
                  ),
                if (home && widget.light == LifeDaylight.night)
                  const IgnorePointer(
                    child: CustomPaint(painter: _NightWindowStars()),
                  ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xad100b1b),
                        Colors.transparent,
                        Colors.transparent,
                        Color(0x80100917),
                      ],
                      stops: [0, .30, .74, 1],
                    ),
                  ),
                ),
                for (final item in _decor.values)
                  IgnorePointer(
                    child: Align(
                      alignment: item.slot.position,
                      child: item.image(
                        height: item.slot == RoomSlot.rug ? 88 : 61,
                      ),
                    ),
                  ),
                Align(alignment: const Alignment(0, .91), child: character),
                if (widget.decorated)
                  const Align(
                    alignment: Alignment(-.74, -.48),
                    child: Icon(
                      Icons.workspace_premium,
                      color: Color(0xffffd392),
                      size: 28,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 74, 12, 18),
                  child: Stack(
                    children: [
                      for (final hotspot in widget.hotspots)
                        Align(
                          alignment: hotspot.position,
                          child: _HotspotButton(item: hotspot),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  top: 15,
                  right: 62,
                  child: Text(
                    widget.place.title(context),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: Colors.white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 6,
                  child: IconButton.filledTonal(
                    tooltip: hu ? 'Helyszín tárgyai' : 'Objects around you',
                    onPressed: _objectList,
                    icon: const Icon(Icons.touch_app_outlined),
                  ),
                ),
                if (home)
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xd91b1023),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Text(widget.light.text(hu)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Semantics(
            liveRegion: true,
            child: ColoredBox(
              color: const Color(0xff25192d),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 13, 20, 16),
                child: Text(widget.dialogue, textAlign: TextAlign.center),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension on LifeDaylight {
  bool get allowsIdleMotion => this != LifeDaylight.night;
  int get idleSeconds => this == LifeDaylight.evening ? 16 : 9;
}

class _NightWindowStars extends CustomPainter {
  const _NightWindowStars();

  @override
  void paint(Canvas canvas, Size size) {
    // Positions are on the glass of the original room illustration.
    const image = Size(1050, 1400);
    final scale = math.max(
      size.width / image.width,
      size.height / image.height,
    );
    final width = image.width * scale;
    final height = image.height * scale;
    final origin = Offset((size.width - width) / 2, (size.height - height) / 2);
    const points = [
      (.383, .112, .85),
      (.440, .149, 1.20),
      (.399, .177, .80),
      (.359, .204, 1.25),
      (.485, .209, .70),
      (.422, .233, 1.10),
      (.372, .271, .92),
      (.447, .281, .73),
      (.392, .307, .71),
    ];
    final glow = Paint()
      ..color = const Color(0x8094aaff)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final star = Paint()..color = const Color(0xf5eef3ff);
    for (final (x, y, radius) in points) {
      final center = origin + Offset(width * x, height * y);
      canvas.drawCircle(center, radius * 2, glow);
      canvas.drawCircle(center, radius, star);
    }
  }

  @override
  bool shouldRepaint(_NightWindowStars oldDelegate) => false;
}

class _HotspotButton extends StatelessWidget {
  const _HotspotButton({required this.item});
  final LifeHotspot item;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    key: ValueKey(item.id),
    tooltip: item.label,
    style: IconButton.styleFrom(
      foregroundColor: const Color(0xffffe4b3),
      backgroundColor: const Color(0xd922162c),
      side: const BorderSide(color: Color(0x99ffd596)),
    ),
    onPressed: item.run,
    icon: Icon(item.icon, size: 21),
  );
}

class LifeArt extends StatelessWidget {
  const LifeArt(this.asset, {super.key, this.alignment = Alignment.center});
  final String asset;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => LifeMediaImage(
    asset,
    asset: asset == 'star-run'
        ? 'assets/life_complete/star-run.webp'
        : 'assets/life/$asset.webp',
    alignment: alignment,
  );
}

class LifeWorldMap extends StatelessWidget {
  const LifeWorldMap({
    super.key,
    required this.open,
    required this.progress,
    this.destinations = const [],
  });
  final void Function(UniversePlace) open;
  final int? progress;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    const positions = [
      (UniversePlace.forest, Alignment(-.95, -.58)),
      (UniversePlace.observatory, Alignment(.96, -.27)),
      (UniversePlace.home, Alignment(-.96, .28)),
      (UniversePlace.arcade, Alignment(.97, .61)),
    ];
    return UniversePage(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: SizedBox(
            height:
                MediaQuery.sizeOf(context).height.clamp(470, 800).toDouble() *
                .67,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const LifeArt('map'),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xd91b1023),
                        Colors.transparent,
                        Colors.transparent,
                        Color(0xb5100a18),
                      ],
                      stops: [0, .27, .7, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 54, 12, 43),
                  child: Stack(
                    children: [
                      for (final (place, position) in positions)
                        Align(
                          alignment: position,
                          child: SizedBox(
                            width: 138,
                            child: FilledButton(
                              key: ValueKey('universe-place-${place.name}'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xe5211830),
                                foregroundColor: const Color(0xffffe2b0),
                                side: const BorderSide(
                                  color: Color(0x99d5b5f4),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 10,
                                ),
                              ),
                              onPressed: () => open(place),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(place.icon),
                                  Text(
                                    place.title(context),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: 17,
                  top: 12,
                  right: 17,
                  child: Text(
                    hu ? 'Menti világa' : 'Menti’s world',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (progress != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: Text(
                      hu
                          ? 'Kalanderdő · $progress / 28 állomás'
                          : 'Adventure Woods · $progress / 28 stops',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
          ),
        ),
        ...destinations,
      ],
    );
  }
}
