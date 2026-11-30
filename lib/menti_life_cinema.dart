import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_alive_preview.dart';
import 'menti_animation_player.dart';
import 'menti_identity/menti_avatar_renderer.dart';
import 'menti_life_stage.dart';
import 'menti_reaction_engine.dart';
import 'menti_universe.dart' show UniversePage;
import 'menti_universe_scene.dart';

class LifeCinema extends StatefulWidget {
  const LifeCinema({super.key});

  @override
  State<LifeCinema> createState() => _LifeCinemaState();
}

class _LifeCinemaState extends State<LifeCinema> {
  var _activity = 0;
  MentiLifeReaction? _reaction;

  void _play(MentiLifeReaction reaction) {
    final controller = MentiAnimationScope.of(context)?.controller;
    setState(() {
      _activity++;
      _reaction = reaction;
    });
    controller?.request(
      reaction,
      token: 'cinema-${identityHashCode(this)}-$_activity',
      manual: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final scenes = {
      MentiLifeReaction.welcome: hu ? 'Üdvözlés' : 'Welcome',
      MentiLifeReaction.wink: hu ? 'Kacsintás' : 'Wink',
      MentiLifeReaction.thinking: hu ? 'Gondolkodás' : 'Thinking',
    };
    return Scaffold(
      appBar: AppBar(title: Text(hu ? 'Menti televíziója' : 'Menti’s TV')),
      body: UniversePage(
        children: [
          LifeStage(
            place: UniversePlace.arcade,
            light: LifeDaylight.evening,
            character: const MentiCurrentAvatar(
              size: 182,
              legacyChild: SizedBox.shrink(),
            ),
            onTalk: () => _play(_reaction ?? MentiLifeReaction.welcome),
            dialogue:
                scenes[_reaction] ??
                (hu ? 'Válassz egy jelenetet.' : 'Choose a scene.'),
            activity: _activity,
            hotspots: [
              for (final (index, scene) in scenes.entries.indexed)
                LifeHotspot(
                  'cinema-${scene.key.name}',
                  Alignment(-.9 + index * .87, -.8),
                  Icons.play_circle_outline,
                  scene.value,
                  () => _play(scene.key),
                ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final scene in scenes.entries)
                ActionChip(
                  label: Text(scene.value),
                  onPressed: () => _play(scene.key),
                ),
            ],
          ),
          if (const bool.fromEnvironment('MENTI_ALIVE_REVIEW'))
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MentiAlivePreviewPage(
                    developerPreview: true,
                    studioMode: true,
                  ),
                ),
              ),
              child: Text(
                hu ? 'Média-jóváhagyási előnézet' : 'Media approval preview',
              ),
            ),
        ],
      ),
    );
  }
}
