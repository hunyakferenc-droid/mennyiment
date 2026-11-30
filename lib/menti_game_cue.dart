import 'package:flutter/material.dart';

import 'menti_motion.dart';
import 'menti_life_stage.dart';
import 'menti_universe_scene.dart';

/// Large, high contrast game cues. Color accompanies a symbol and text.
class MentiGameCue extends StatelessWidget {
  const MentiGameCue({
    super.key,
    required this.place,
    required this.icon,
    required this.label,
    this.beat,
    this.duration,
  });

  final UniversePlace place;
  final IconData icon;
  final String label;
  final Object? beat;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final (_, _, accent) = place.palette(true);
    final motion = MentiMotionScope.animateOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Positioned.fill(child: LifeArt(place.name)),
          const Positioned.fill(child: ColoredBox(color: Color(0xa119122a))),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey(beat),
                  tween: Tween(begin: motion ? .75 : 1, end: 1),
                  duration: motion
                      ? const Duration(milliseconds: 300)
                      : Duration.zero,
                  curve: Curves.easeOutBack,
                  child: Icon(icon, color: accent, size: 44),
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (motion && duration != null) ...[
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    key: ValueKey(('timer', beat)),
                    tween: Tween(begin: 1, end: 0),
                    duration: duration!,
                    builder: (context, remaining, _) => ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: remaining,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
