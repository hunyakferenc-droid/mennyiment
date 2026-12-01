import 'dart:async';

import 'menti_life_constellations.dart';
import 'menti_life_dialogue.dart';
import 'menti_life_stage.dart';
import 'menti_universe_sound.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'menti_animation_player.dart';
import 'menti_companion.dart';
import 'menti_life_events.dart';
import 'menti_star_run.dart';
import 'menti_identity/menti_avatar_renderer.dart';
import 'menti_reaction_engine.dart';
import 'menti_universe_scene.dart';

class UniversePage extends StatelessWidget {
  const UniversePage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            for (final child in children)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
          ],
        ),
      ),
    ),
  );
}

class UniverseAction extends StatelessWidget {
  const UniverseAction({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.tint,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? Theme.of(context).colorScheme.secondary;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      leading: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: color),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    );
  }
}

class UniverseVisit extends StatefulWidget {
  const UniverseVisit({
    super.key,
    required this.place,
    required this.actions,
    this.home = false,
    this.name = 'Menti',
    this.now,
    this.roomObjects = const [],
    this.onChat,
    this.returning = false,
    this.introduction,
  });

  final UniversePlace place;
  final List<Widget> actions;
  final bool home;
  final String name;
  final DateTime? now;
  final List<LifeHotspot> roomObjects;
  final VoidCallback? onChat;
  final bool returning;
  final String? introduction;

  @override
  State<UniverseVisit> createState() => _UniverseVisitState();
}

class _UniverseVisitState extends State<UniverseVisit> {
  final MentiCompanion _companion = const LocalMentiCompanion();
  CompanionPrompt _prompt = CompanionPrompt.greet;
  int _turn = 0, _lastLocalPresentation = 0;
  String? _localReply;
  bool _lamp = false;
  bool _decorated = false;
  Timer? _time;
  LifeDialogue? _dialogue;
  LifeTone _tone = LifeTone.friendly;
  final _greetings = <(LifeTopic, bool), String>{};

  @override
  void initState() {
    super.initState();
    if (widget.home) {
      _loadDecoration();
      _loadLife();
      LifeProfile.changes.addListener(_loadTone);
      _time = Timer.periodic(
        const Duration(minutes: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _time?.cancel();
    if (widget.home) LifeProfile.changes.removeListener(_loadTone);
    super.dispose();
  }

  Future<void> _loadLife() async {
    try {
      final dialogue = await LifeDialogue.load();
      if (!mounted) return;
      setState(() => _dialogue = dialogue);
      await _loadTone();
    } catch (_) {
      // The original greeting stays available when the asset cannot be read.
    }
  }

  Future<void> _loadTone() async {
    try {
      final profile = await LifeProfile.read();
      if (!mounted || _tone == profile.tone) return;
      setState(() {
        _tone = profile.tone;
        _greetings.clear();
        _localReply = null;
      });
    } catch (_) {
      // The original greeting stays available when preferences cannot be read.
    }
  }

  Future<void> _loadDecoration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final record = prefs.getInt(starRunRecordKey) ?? 0;
      if (mounted && record >= 3) setState(() => _decorated = true);
    } catch (_) {
      // A damaged record must not prevent the home scene from opening.
    }
  }

  void _speak(CompanionPrompt prompt, MentiLifeReaction reaction) {
    final session = MentiAnimationScope.of(context);
    final hu = appStrings(context).localeName == 'hu';
    final topic = switch (prompt) {
      CompanionPrompt.discover => LifeTopic.journey,
      CompanionPrompt.celebrate => LifeTopic.result,
      CompanionPrompt.encourage => LifeTopic.goal,
      CompanionPrompt.pause => LifeTopic.mood,
      CompanionPrompt.greet => LifeTopic.returning,
      CompanionPrompt.touch => null,
    };
    UniverseSoundScope.chimeOf(context)?.call();
    setState(() {
      _prompt = prompt;
      _turn++;
      _localReply = topic == null ? null : _dialogue?.reply(topic, _tone, hu);
      _lastLocalPresentation = session?.home?.presentations ?? 0;
    });
    if (widget.home && prompt == CompanionPrompt.touch) {
      session?.home?.requestWink();
    } else {
      session?.controller.request(
        reaction,
        token: 'universe-${identityHashCode(this)}-$_turn',
        manual: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = appStrings(context).localeName;
    final hu = code == 'hu';
    final light = LifeDaylight.at(widget.now ?? DateTime.now());
    final topic = widget.returning
        ? LifeTopic.returning
        : LifeTopic.greeting(light);
    final greeting = _dialogue == null
        ? null
        : _greetings.putIfAbsent((
            topic,
            hu,
          ), () => _dialogue!.reply(topic, _tone, hu));
    final place = widget.place;
    final caption = _turn == 0 && !widget.home
        ? switch (place) {
            UniversePlace.forest =>
              hu
                  ? 'Nézd, friss nyomok a fák között.'
                  : 'Look, fresh tracks between the trees.',
            UniversePlace.observatory =>
              hu
                  ? 'A távcsőben tisztán látszik a fényük.'
                  : 'The telescope brings their light into focus.',
            UniversePlace.arcade =>
              hu
                  ? 'A gépek készen állnak. Legyen egy menet?'
                  : 'The games are ready. Fancy a round?',
            UniversePlace.home => widget.name,
          }
        : _turn == 0 && greeting != null
        ? greeting
        : _turn == 0 && widget.name != 'Menti'
        ? (hu
              ? 'Szia, itt ${widget.name}! Merre induljunk?'
              : 'Hi, ${widget.name} here! Where shall we go?')
        : _localReply ?? _companion.reply(_prompt, language: code, turn: _turn);
    final (object, label, prompt, reaction) = switch (place) {
      UniversePlace.home => (
        Icons.lightbulb_outline,
        hu ? 'Kapcsold fel a lámpát' : 'Switch on the lamp',
        CompanionPrompt.encourage,
        MentiLifeReaction.encouragement,
      ),
      UniversePlace.forest => (
        Icons.signpost_outlined,
        hu ? 'Nézd meg a jelzőtáblát' : 'Read the trail sign',
        CompanionPrompt.discover,
        MentiLifeReaction.thinking,
      ),
      UniversePlace.observatory => (
        Icons.auto_awesome_outlined,
        hu ? 'Nézz a távcsőbe' : 'Look through the telescope',
        CompanionPrompt.pause,
        MentiLifeReaction.rest,
      ),
      UniversePlace.arcade => (
        Icons.electric_bolt_outlined,
        hu ? 'Kapcsold be a játékautomatát' : 'Turn on the arcade cabinet',
        CompanionPrompt.celebrate,
        MentiLifeReaction.joy,
      ),
    };
    final session = widget.home ? MentiAnimationScope.of(context)?.home : null;
    void touch() => _speak(CompanionPrompt.touch, MentiLifeReaction.wink);
    Widget scene(String dialogue) => LifeStage(
      place: place,
      decorated: _decorated,
      light: light,
      lamp: _lamp,
      activity: _turn,
      dialogue: dialogue,
      onTalk: touch,
      hotspots: [
        LifeHotspot(
          'universe-object',
          const Alignment(-.96, -.27),
          object,
          label,
          () {
            if (widget.home) _lamp = !_lamp;
            _speak(prompt, reaction);
          },
        ),
        ...widget.roomObjects,
        if (place == UniversePlace.observatory)
          LifeHotspot(
            'life-telescope-sky',
            const Alignment(.96, -.30),
            Icons.travel_explore,
            hu ? 'Csillagképek felfedezése' : 'Explore the constellations',
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LifeConstellations(),
              ),
            ),
          ),
      ],
      character: MentiCurrentAvatar(
        key: ValueKey(widget.home ? 'home-menti' : 'universe-visitor'),
        onTap: touch,
        legacyChild: const SizedBox.shrink(),
        size: (MediaQuery.sizeOf(context).width * (widget.home ? .54 : .43))
            .clamp(126.0, 225.0),
        reaction: _turn == 0 ? null : 'personality',
      ),
    );
    return UniversePage(
      children: [
        if (widget.introduction case final String introduction)
          Text(
            introduction,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
        if (session == null)
          scene(caption)
        else
          ListenableBuilder(
            listenable: session,
            builder: (context, _) => scene(switch (session.presentations >
                    _lastLocalPresentation
                ? session.event
                : null) {
              MentiLifeEvent.journalSaved => appStrings(context).homeSavedReply,
              MentiLifeEvent.xpEarned => appStrings(context).homeXpReply,
              MentiLifeEvent.xpMilestone => appStrings(context).homeLevelReply,
              MentiLifeEvent.checkInSaved || MentiLifeEvent.difficultDay =>
                _companion.reply(CompanionPrompt.encourage, language: code),
              _ => caption,
            }),
          ),
        if (widget.actions.isNotEmpty) widget.actions.first,
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (widget.onChat != null)
              FilledButton.tonalIcon(
                key: const ValueKey('life-open-chat'),
                onPressed: widget.onChat,
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(hu ? 'Beszélgess Mentivel' : 'Chat with Menti'),
              ),
            if (widget.home)
              OutlinedButton.icon(
                onPressed: () =>
                    _speak(CompanionPrompt.pause, MentiLifeReaction.rest),
                icon: const Icon(Icons.nightlight_outlined),
                label: Text(hu ? 'Pihenjünk egy percet' : 'Let’s take a pause'),
              ),
          ],
        ),
        ...widget.actions.skip(1),
      ],
    );
  }
}
