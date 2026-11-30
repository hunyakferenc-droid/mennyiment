import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_motion.dart';

enum UniversePlace {
  home,
  forest,
  observatory,
  arcade;

  String title(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    return switch (this) {
      home => hu ? 'Menti otthona' : 'Menti’s home',
      forest => hu ? 'Kalanderdő' : 'Adventure Woods',
      observatory => hu ? 'Csillagpark' : 'Starlight Park',
      arcade => hu ? 'Játékterem' : 'The Arcade',
    };
  }

  IconData get icon => switch (this) {
    home => Icons.home_rounded,
    forest => Icons.forest_rounded,
    observatory => Icons.nightlight_round,
    arcade => Icons.sports_esports_rounded,
  };

  (Color, Color, Color) palette(bool night) => switch (this) {
    home =>
      night
          ? (
              const Color(0xff241938),
              const Color(0xff643657),
              const Color(0xffffcb91),
            )
          : (
              const Color(0xff4b2643),
              const Color(0xffb95d58),
              const Color(0xffffd296),
            ),
    forest => (
      const Color(0xff103536),
      const Color(0xff416757),
      const Color(0xffbdeaa5),
    ),
    observatory => (
      const Color(0xff151d43),
      const Color(0xff493e75),
      const Color(0xffc5c6ff),
    ),
    arcade => (
      const Color(0xff30163f),
      const Color(0xff683964),
      const Color(0xffffa6dc),
    ),
  };
}

/// A scene moves the existing portrait as a single layer. It never redraws it.
class UniverseScene extends StatefulWidget {
  const UniverseScene({
    super.key,
    required this.place,
    required this.character,
    required this.caption,
    required this.onCharacter,
    this.night = true,
    this.reaction = 0,
    this.decorated = false,
  });

  final UniversePlace place;
  final Widget character;
  final String caption;
  final VoidCallback onCharacter;
  final bool night;
  final int reaction;
  final bool decorated;

  @override
  State<UniverseScene> createState() => _UniverseSceneState();
}

class _UniverseSceneState extends State<UniverseScene>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  bool _motion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = MentiMotionScope.animateOf(context);
    if (motion == _motion) return;
    _motion = motion;
    if (motion) {
      _pulse.forward(from: 0);
    } else {
      _pulse.reset();
    }
  }

  @override
  void didUpdateWidget(UniverseScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_motion && oldWidget.reaction != widget.reaction) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final night = widget.night;
    final (_, _, accent) = place.palette(night);
    final hu = appStrings(context).localeName == 'hu';
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: UniverseBackdrop(place, night: night)),
          ),
          if (widget.decorated)
            PositionedDirectional(
              end: 30,
              top: 74,
              child: Icon(Icons.auto_awesome, color: accent, size: 34),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    place.title(context),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: accent),
                  ),
                ),
                const SizedBox(height: 6),
                Semantics(
                  label: hu ? 'Menti megszólítása' : 'Talk to Menti',
                  button: true,
                  container: true,
                  onTap: widget.onCharacter,
                  excludeSemantics: true,
                  child: InkWell(
                    key: const ValueKey('universe-character-tap'),
                    borderRadius: BorderRadius.circular(32),
                    onTap: widget.onCharacter,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      child: widget.character,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                          0,
                          -9 * math.sin(_pulse.value * math.pi),
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff100c19).withValues(alpha: .86),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.withValues(alpha: .42)),
                    ),
                    child: Text(widget.caption, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UniverseBackdrop extends CustomPainter {
  const UniverseBackdrop(this.place, {this.night = true});

  final UniversePlace place;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final (top, bottom, accent) = place.palette(night);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom, const Color(0xff100d1a)],
          stops: const [0, .64, 1],
        ).createShader(rect),
    );
    final light = Rect.fromCircle(
      center: Offset(size.width * .70, size.height * .39),
      radius: size.shortestSide * .62,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [accent.withValues(alpha: .39), accent.withValues(alpha: 0)],
        ).createShader(light),
    );
    final w = size.width;
    final h = size.height;
    final ink = Paint();
    final random = math.Random(place.index + 9);
    for (var i = 0; i < 30; i++) {
      ink.color = accent.withValues(alpha: .16 + random.nextDouble() * .45);
      canvas.drawCircle(
        Offset(w * random.nextDouble(), h * random.nextDouble() * .77),
        .7 + random.nextDouble() * 1.5,
        ink,
      );
    }

    switch (place) {
      case UniversePlace.home:
        final window = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .60, h * .12, w * .34, h * .58),
          const Radius.circular(44),
        );
        ink.color = top.withValues(alpha: .65);
        canvas.drawRRect(window, ink);
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = accent.withValues(alpha: .36);
        canvas.drawRRect(window, ink);
        canvas.drawLine(
          Offset(w * .77, h * .13),
          Offset(w * .77, h * .69),
          ink,
        );
        canvas.drawLine(
          Offset(w * .61, h * .40),
          Offset(w * .93, h * .40),
          ink,
        );
        ink.style = PaintingStyle.fill;
        ink.color = accent.withValues(alpha: .75);
        canvas.drawCircle(Offset(w * .86, h * .29), 12, ink);
      case UniversePlace.forest:
        for (var i = 0; i < 19; i++) {
          final x = i * w / 18;
          final base = h * (.58 + random.nextDouble() * .35);
          final height = h * (.15 + random.nextDouble() * .36);
          ink.color = Color.lerp(
            top,
            const Color(0xff071e24),
            i.isEven ? .40 : .73,
          )!;
          canvas.drawPath(
            Path()
              ..moveTo(x - 25, base)
              ..lineTo(x, base - height)
              ..lineTo(x + 25, base)
              ..close(),
            ink,
          );
        }
      case UniversePlace.observatory:
        ink.color = accent.withValues(alpha: .78);
        canvas.drawCircle(
          Offset(w * .78, h * .29),
          size.shortestSide * .09,
          ink,
        );
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = accent.withValues(alpha: .34);
        for (var i = 1; i <= 3; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(w * .78, h * .29),
              width: w * .14 * i,
              height: h * .065 * i,
            ),
            ink,
          );
        }
        ink.style = PaintingStyle.fill;
      case UniversePlace.arcade:
        for (var i = 0; i < 10; i++) {
          ink
            ..strokeWidth = 1
            ..color = accent.withValues(alpha: .21);
          canvas.drawLine(
            Offset(w * .5, h * .56),
            Offset(w * (i / 5 - .4), h),
            ink,
          );
          final y = h * (.55 + i * i * .006);
          canvas.drawLine(Offset(0, y), Offset(w, y), ink);
        }
    }
    for (var i = 0; i < 2; i++) {
      ink.color = top.withValues(alpha: .56);
      canvas.drawPath(
        Path()
          ..moveTo(0, h * (.76 + i * .09))
          ..quadraticBezierTo(
            w * .48,
            h * (.91 + i * .05),
            w,
            h * (.70 + i * .12),
          )
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        ink,
      );
    }
  }

  @override
  bool shouldRepaint(UniverseBackdrop oldDelegate) =>
      oldDelegate.place != place || oldDelegate.night != night;
}
