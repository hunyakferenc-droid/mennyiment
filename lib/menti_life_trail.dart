import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_life_stage.dart';

class LifeTrail extends StatelessWidget {
  const LifeTrail({
    super.key,
    required this.completed,
    required this.titles,
    required this.onInspect,
  });

  final int completed;
  final List<String> titles;
  final ValueChanged<int> onInspect;

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final buttonColor = Theme.of(context).colorScheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: Stack(
        children: [
          const Positioned.fill(child: LifeArt('forest')),
          const Positioned.fill(child: ColoredBox(color: Color(0x7d0b221b))),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(7),
                  child: Text(
                    hu ? 'Az erdei ösvény' : 'The woodland trail',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                for (var week = 0; week < 4; week++)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (var step = 0; step < 7; step++)
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final index =
                                  week * 7 + (week.isEven ? step : 6 - step);
                              final done = index < completed;
                              final current = index == completed;
                              return IconButton(
                                padding: EdgeInsets.zero,
                                tooltip: titles[index],
                                onPressed: done || current
                                    ? () => onInspect(index)
                                    : null,
                                icon: Icon(
                                  done
                                      ? Icons.check_circle
                                      : current
                                      ? Icons.location_on
                                      : Icons.circle_outlined,
                                  color: done || current
                                      ? buttonColor
                                      : const Color(0xffb4bfb8),
                                  size: current ? 26 : 19,
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
