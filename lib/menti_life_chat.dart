import 'dart:async';

import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_identity/menti_avatar_renderer.dart';
import 'menti_life_dialogue.dart';
import 'menti_life_stage.dart';
import 'menti_speech.dart';
import 'menti_universe.dart' show UniversePage;

class MentiLifeChat extends StatefulWidget {
  const MentiLifeChat({
    super.key,
    required this.onPlay,
    required this.onJourney,
    this.speech = const PlatformMentiSpeech(),
  });

  final VoidCallback onPlay, onJourney;
  final MentiSpeech speech;

  @override
  State<MentiLifeChat> createState() => _MentiLifeChatState();
}

class _MentiLifeChatState extends State<MentiLifeChat>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _turns = <(bool, String)>[];
  final _topics = <LifeTopic>{};
  final _notes = <String>[];
  late final Future<LifeDialogue> _dialogue = LifeDialogue.load();
  LifeProfile _profile = const LifeProfile();
  LifeTopic _topic = LifeTopic.mood;
  bool _profileReady = false;
  bool _voiceUnavailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await LifeProfile.read();
      if (mounted) {
        setState(() {
          _profile = profile;
          _profileReady = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _profileReady = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(widget.speech.stop());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.speech.stop());
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _settings() async {
    unawaited(widget.speech.stop());
    final profile = await Navigator.of(context).push<LifeProfile>(
      MaterialPageRoute(builder: (_) => LifePreferences(initial: _profile)),
    );
    if (mounted && profile != null) {
      setState(() {
        _profile = profile;
        _profileReady = true;
        _voiceUnavailable = false;
      });
    }
  }

  void _append(String reply, {String? message}) {
    setState(() {
      if (message != null) _turns.add((true, message));
      _turns.add((false, reply));
      if (_turns.length > 60) _turns.removeRange(0, _turns.length - 60);
      _voiceUnavailable = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _send(LifeDialogue dialogue, bool hu, {LifeTopic? topic}) {
    final message = topic == null ? _input.text.trim() : '';
    if (topic == null && message.isEmpty) return;
    _topic = topic ?? LifeDialogue.topicOf(message, _topic);
    _topics.add(_topic);
    if (message.isNotEmpty) {
      _notes.add(message);
      if (_notes.length > 3) _notes.removeAt(0);
      _input.clear();
    }
    final reply = dialogue.reply(_topic, _profile.tone, hu);
    final favorite = _profile.favorite;
    final preferredGame = switch (favorite) {
      'star' => hu ? 'Csillagfutam' : 'Star Run',
      'rhythm' => hu ? 'Ritmus' : 'Rhythm',
      'memory' => hu ? 'Emlékminta' : 'Memory Pattern',
      _ => '',
    };
    final suffix = _topic == LifeTopic.play && preferredGame.isNotEmpty
        ? (hu
              ? ' A kedvenced: $preferredGame.'
              : ' Your favourite is $preferredGame.')
        : '';
    _append('$reply$suffix', message: message.isEmpty ? null : message);
  }

  String _label(LifeTopic topic, bool hu) => switch (topic) {
    LifeTopic.mood => hu ? 'A napom' : 'My day',
    LifeTopic.play => hu ? 'Játékötlet' : 'Game idea',
    LifeTopic.journey => hu ? 'Kaland' : 'Adventure',
    LifeTopic.goal => hu ? 'Saját cél' : 'My goal',
    _ => hu ? 'Beszélgetés' : 'Chat',
  };

  void _recap(bool hu) {
    final subject = _topics.map((topic) => _label(topic, hu)).join(' · ');
    final notes = _notes.map((note) => '„$note”').join('\n');
    _append(
      [
        if (subject.isNotEmpty)
          hu ? 'Érintett témák: $subject' : 'Topics covered: $subject',
        if (notes.isNotEmpty)
          hu ? 'Utolsó mondataid:\n$notes' : 'Your recent notes:\n$notes',
        if (_profile.memory && _profile.goal.isNotEmpty)
          hu ? 'Mentett cél: ${_profile.goal}' : 'Saved goal: ${_profile.goal}',
        if (_profile.memory && _profile.activity.isNotEmpty)
          hu
              ? 'Korábbi tevékenység: ${_profile.activity}'
              : 'Past activity: ${_profile.activity}',
      ].join('\n'),
    );
  }

  Future<void> _say(String line, bool hu) async {
    try {
      final ok = await widget.speech
          .say(line, hu ? 'hu' : 'en', _profile.volume)
          .timeout(
            const Duration(seconds: 8),
            onTimeout: () {
              unawaited(widget.speech.stop());
              return false;
            },
          );
      if (mounted) setState(() => _voiceUnavailable = !ok);
    } catch (_) {
      if (mounted) setState(() => _voiceUnavailable = true);
    }
  }

  void _leave(VoidCallback action) {
    unawaited(widget.speech.stop());
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final greeting = hu
        ? 'Szia! Miről beszélgessünk?'
        : 'Hi! What shall we talk about?';
    final nickname = _profile.nickname;
    final hello = nickname.isEmpty
        ? greeting
        : (hu
              ? 'Szia, $nickname! Miről beszélgessünk?'
              : 'Hi, $nickname! What shall we talk about?');
    return Scaffold(
      appBar: AppBar(
        title: Text(hu ? 'Beszélgetés Mentivel' : 'Chat with Menti'),
        actions: [
          IconButton(
            tooltip: hu
                ? 'Hang, stílus és emlékezet'
                : 'Voice, style and memory',
            onPressed: _profileReady ? _settings : null,
            icon: const Icon(Icons.tune),
          ),
          IconButton(
            tooltip: hu ? 'Beszélgetés törlése' : 'Clear chat',
            onPressed: _turns.isEmpty
                ? null
                : () => setState(() {
                    unawaited(widget.speech.stop());
                    _turns.clear();
                    _notes.clear();
                    _topics.clear();
                    _voiceUnavailable = false;
                  }),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<LifeDialogue>(
          future: _dialogue,
          builder: (context, state) {
            if (state.hasError) {
              return Center(
                child: Text(
                  hu
                      ? 'A helyi párbeszédek nem tölthetők be.'
                      : 'Local dialogue could not be loaded.',
                ),
              );
            }
            if (!state.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final turns = [(false, hello), ..._turns];
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 660),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        controller: _scroll,
                        padding: const EdgeInsets.all(13),
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: const SizedBox(
                              height: 113,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  LifeArt(
                                    'home',
                                    alignment: Alignment.topCenter,
                                  ),
                                  Align(
                                    alignment: Alignment(0, .85),
                                    child: MentiCurrentAvatar(
                                      size: 76,
                                      legacyChild: SizedBox.shrink(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Text(
                              hu
                                  ? 'Helyi beszélgetés. A szabad szöveg témát választ, és az összefoglalóhoz a megnyitott beszélgetésben marad.'
                                  : 'Local chat. Free text selects a topic and stays in this open chat for the recap.',
                            ),
                          ),
                          if (!_profileReady)
                            TextButton(
                              onPressed: _loadProfile,
                              child: Text(
                                hu
                                    ? 'Beállítások újraolvasása'
                                    : 'Reload preferences',
                              ),
                            ),
                          for (final (index, (mine, line)) in turns.indexed)
                            Align(
                              alignment: mine
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Color(
                                      mine ? 0xff4e3561 : 0xff292039,
                                    ),
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    child: Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(line),
                                        if (!mine &&
                                            _profile.voice &&
                                            _profile.volume > 0 &&
                                            index == turns.length - 1)
                                          IconButton(
                                            key: const ValueKey('life-read'),
                                            tooltip: hu
                                                ? 'Felolvasás'
                                                : 'Read aloud',
                                            icon: const Icon(
                                              Icons.volume_up_outlined,
                                            ),
                                            onPressed: () => _say(line, hu),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_voiceUnavailable)
                            Text(
                              hu
                                  ? 'Ehhez a nyelvhez nincs használható helyi rendszerhang.'
                                  : 'No usable offline system voice is available for this language.',
                            ),
                          Wrap(
                            spacing: 7,
                            runSpacing: 5,
                            children: [
                              for (final topic in [
                                LifeTopic.mood,
                                LifeTopic.play,
                                LifeTopic.journey,
                                LifeTopic.goal,
                              ])
                                OutlinedButton(
                                  onPressed: () =>
                                      _send(state.data!, hu, topic: topic),
                                  child: Text(_label(topic, hu)),
                                ),
                              if (_turns.isNotEmpty ||
                                  _profile.goal.isNotEmpty ||
                                  _profile.activity.isNotEmpty)
                                OutlinedButton(
                                  onPressed: () => _recap(hu),
                                  child: Text(hu ? 'Összefoglaló' : 'Recap'),
                                ),
                              if (_topic == LifeTopic.play)
                                OutlinedButton(
                                  onPressed: () => _leave(widget.onPlay),
                                  child: Text(
                                    hu
                                        ? 'Játékterem megnyitása'
                                        : 'Open arcade',
                                  ),
                                ),
                              if (_topic == LifeTopic.journey)
                                OutlinedButton(
                                  onPressed: () => _leave(widget.onJourney),
                                  child: Text(
                                    hu
                                        ? 'Kalanderdő megnyitása'
                                        : 'Open Adventure Woods',
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                      child: TextField(
                        key: const ValueKey('life-chat-input'),
                        controller: _input,
                        maxLength: 240,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(state.data!, hu),
                        decoration: InputDecoration(
                          labelText: hu ? 'Írj Mentinek' : 'Write to Menti',
                          suffixIcon: IconButton(
                            key: const ValueKey('life-chat-send'),
                            tooltip: hu ? 'Küldés' : 'Send',
                            icon: const Icon(Icons.send),
                            onPressed: () => _send(state.data!, hu),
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
}

class LifePreferences extends StatefulWidget {
  const LifePreferences({super.key, required this.initial});
  final LifeProfile initial;

  @override
  State<LifePreferences> createState() => _LifePreferencesState();
}

class _LifePreferencesState extends State<LifePreferences> {
  late var _tone = widget.initial.tone;
  late var _enabled = widget.initial.voice;
  late var _volume = widget.initial.volume;
  late var _memory = widget.initial.memory;
  late var _favorite = widget.initial.favorite;
  late final _name = TextEditingController(text: widget.initial.nickname);
  late final _goal = TextEditingController(text: widget.initial.goal);
  late final _activity = TextEditingController(text: widget.initial.activity);
  late final _note = TextEditingController(text: widget.initial.note);
  bool _saving = false, _failed = false;

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    _activity.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final profile = LifeProfile(
      tone: _tone,
      voice: _enabled,
      volume: _volume,
      memory: _memory,
      nickname: _memory ? _name.text.trim() : '',
      goal: _memory ? _goal.text.trim() : '',
      favorite: _memory ? _favorite : '',
      activity: _memory ? _activity.text.trim() : '',
      note: _memory ? _note.text.trim() : '',
    );
    try {
      await profile.save();
      if (mounted) Navigator.pop(context, profile);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final labels = {
      '': hu ? 'Nincs' : 'None',
      'star': hu ? 'Csillagfutam' : 'Star Run',
      'rhythm': hu ? 'Ritmus' : 'Rhythm',
      'memory': hu ? 'Emlékminta' : 'Memory Pattern',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(hu ? 'Menti beállításai' : 'Menti preferences'),
      ),
      body: UniversePage(
        children: [
          Text(
            hu ? 'Beszélgetési stílus' : 'Conversation style',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final tone in LifeTone.values)
                ChoiceChip(
                  label: Text(tone.label(hu)),
                  selected: _tone == tone,
                  onSelected: _saving
                      ? null
                      : (_) => setState(() => _tone = tone),
                ),
            ],
          ),
          SwitchListTile(
            title: Text(
              hu
                  ? 'Rendszerhangos felolvasás'
                  : 'Read aloud with a system voice',
            ),
            subtitle: Text(
              hu
                  ? 'Kérésre, telepített helyi hanggal'
                  : 'On request, with an installed offline voice',
            ),
            value: _enabled,
            onChanged: _saving ? null : (v) => setState(() => _enabled = v),
          ),
          Text(hu ? 'Hangerő' : 'Volume'),
          Slider(
            value: _volume,
            divisions: 20,
            label: '${(_volume * 100).round()}%',
            onChanged: !_enabled || _saving
                ? null
                : (v) => setState(() => _volume = v),
          ),
          SwitchListTile(
            key: const ValueKey('life-memory-switch'),
            title: Text(hu ? 'Helyi emlékezet' : 'Local memory'),
            subtitle: Text(
              hu
                  ? 'A mentés csak az itt megadott mezőkre vonatkozik.'
                  : 'Only the fields you enter here are saved.',
            ),
            value: _memory,
            onChanged: _saving ? null : (v) => setState(() => _memory = v),
          ),
          if (_memory) ...[
            TextField(
              key: const ValueKey('life-memory-name'),
              controller: _name,
              enabled: !_saving,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: hu ? 'Kedvelt megszólítás' : 'Preferred name',
              ),
            ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: InputDecoration(
                labelText: hu ? 'Kedvenc játék' : 'Favourite game',
              ),
              initialValue: labels.containsKey(_favorite) ? _favorite : '',
              items: [
                for (final entry in labels.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: _saving ? null : (value) => _favorite = value ?? '',
            ),
            TextField(
              controller: _goal,
              enabled: !_saving,
              maxLength: 200,
              decoration: InputDecoration(
                labelText: hu ? 'Saját cél' : 'Personal goal',
              ),
            ),
            TextField(
              controller: _activity,
              enabled: !_saving,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: hu ? 'Korábbi tevékenység' : 'Past activity',
              ),
            ),
            TextField(
              controller: _note,
              enabled: !_saving,
              maxLength: 240,
              decoration: InputDecoration(
                labelText: hu ? 'Saját feljegyzés' : 'Personal note',
              ),
            ),
            TextButton(
              onPressed: _saving
                  ? null
                  : () {
                      _memory = false;
                      _save();
                    },
              child: Text(
                hu
                    ? 'Emlékek törlése és kikapcsolás'
                    : 'Delete memories and turn off',
              ),
            ),
          ],
          if (_failed)
            Text(hu ? 'A mentés sikertelen.' : 'Could not save preferences.'),
          FilledButton(
            key: const ValueKey('life-save'),
            onPressed: _saving ? null : _save,
            child: Text(hu ? 'Mentés' : 'Save'),
          ),
        ],
      ),
    );
  }
}
