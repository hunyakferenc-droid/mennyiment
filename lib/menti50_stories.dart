import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'menti_life_stage.dart';
import 'menti_universe.dart';
import 'menti_xp_store.dart';

typedef StoryText = ({String hu, String en});

class IdentityStory {
  const IdentityStory(
    this.id,
    this.scene,
    this.title,
    this.setup,
    this.choices,
  );
  final String id, scene;
  final StoryText title, setup;
  final List<(StoryText, StoryText)> choices;

  static Future<List<IdentityStory>> load() async =>
      parse(await rootBundle.loadString('assets/life_identity/stories.tsv'));

  static List<IdentityStory> parse(String raw) {
    final ids = <String>{};
    StoryText pair(List<String> cells, int i) =>
        (hu: cells[i], en: cells[i + 1]);
    return [
      for (final line in const LineSplitter().convert(raw))
        if (line.trim().isNotEmpty) build(line.split('|'), ids, pair),
    ];
  }

  static IdentityStory build(
    List<String> cells,
    Set<String> ids,
    StoryText Function(List<String>, int) pair,
  ) {
    if (cells.length != 14 ||
        cells.any((cell) => cell.trim().isEmpty) ||
        !ids.add(cells[0]) ||
        !const ['home', 'forest', 'observatory', 'arcade'].contains(cells[1])) {
      throw const FormatException('Invalid story');
    }
    return IdentityStory(cells[0], cells[1], pair(cells, 2), pair(cells, 4), [
      (pair(cells, 6), pair(cells, 8)),
      (pair(cells, 10), pair(cells, 12)),
    ]);
  }
}

class StoryHistory {
  static const key = 'mennyiment_identity_stories_v1';
  static Future<void> _queue = Future<void>.value();

  static Map<String, int> decode(Object? raw) {
    if (raw == null) return {};
    if (raw is! String) throw const FormatException('Invalid story choices');
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded.length > 200 ||
        decoded.entries.any(
          (item) =>
              !RegExp(r'^[a-z0-9-]{1,48}$').hasMatch(item.key) ||
              item.value is! int ||
              (item.value != 0 && item.value != 1),
        )) {
      throw const FormatException('Invalid story choices');
    }
    return Map<String, int>.from(decoded);
  }

  static Future<Map<String, int>> read() async =>
      decode((await SharedPreferences.getInstance()).get(key));

  static Future<Map<String, int>> choose(String id, int choice) {
    final result = _queue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (prefs.containsKey('__mennyiment_restore_rollback_v1')) {
        throw StateError('Restore is active');
      }
      final values = decode(prefs.get(key))..[id] = choice;
      final raw = jsonEncode(values);
      decode(raw);
      if (!await prefs.setString(key, raw)) {
        await prefs.reload();
        throw StateError('Story choice was not saved');
      }
      return values;
    });
    _queue = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}

class MentiStoriesPage extends StatefulWidget {
  const MentiStoriesPage({super.key});

  @override
  State<MentiStoriesPage> createState() => _MentiStoriesPageState();
}

class _MentiStoriesPageState extends State<MentiStoriesPage> {
  late Future<(List<IdentityStory>, Map<String, int>)> _collection = _load();

  Future<(List<IdentityStory>, Map<String, int>)> _load() async =>
      (await IdentityStory.load(), await StoryHistory.read());

  Future<void> _open(IdentityStory story, int? saved) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _StoryVisit(story: story, initial: saved),
      ),
    );
    if (mounted) {
      setState(() {
        _collection = _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    return Scaffold(
      appBar: AppBar(title: Text(hu ? 'Menti Történetek' : 'Menti Stories')),
      body: FutureBuilder(
        future: _collection,
        builder: (context, state) {
          if (state.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _collection = _load();
                }),
                child: Text(hu ? 'Történetek újratöltése' : 'Reload stories'),
              ),
            );
          }
          final items = state.data;
          if (items == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final (stories, history) = items;
          return UniversePage(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: const SizedBox(
                  height: 180,
                  child: LifeArt('observatory'),
                ),
              ),
              Text(
                hu
                    ? 'Rövid történetek a saját döntéseiddel.'
                    : 'Short stories that follow your choices.',
              ),
              for (final story in stories)
                UniverseAction(
                  key: ValueKey('identity-story-${story.id}'),
                  icon: history.containsKey(story.id)
                      ? Icons.bookmark
                      : Icons.auto_stories_outlined,
                  title: hu ? story.title.hu : story.title.en,
                  onTap: () => _open(story, history[story.id]),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StoryVisit extends StatefulWidget {
  const _StoryVisit({required this.story, this.initial});
  final IdentityStory story;
  final int? initial;

  @override
  State<_StoryVisit> createState() => _StoryVisitState();
}

class _StoryVisitState extends State<_StoryVisit> {
  late int? _choice = widget.initial;
  bool _busy = false, _failed = false;

  Future<void> _choose(int value) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final history = await StoryHistory.choose(widget.story.id, value);
      if (mounted) setState(() => _choice = history[widget.story.id]);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
      return;
    }
    try {
      await MentiXpStore.completePositiveDay(
        PositiveLifeAction.story,
        DateTime.now(),
      );
    } catch (_) {
      /* The story ending remains saved. */
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final story = widget.story;
    String localized(StoryText text) => hu ? text.hu : text.en;
    final chosen = _choice;
    return Scaffold(
      appBar: AppBar(title: Text(localized(story.title))),
      body: UniversePage(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(height: 220, child: LifeArt(story.scene)),
          ),
          Text(
            localized(story.setup),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (chosen != null)
            Semantics(
              liveRegion: true,
              child: Text(localized(story.choices[chosen].$2)),
            ),
          if (_failed)
            Text(
              hu
                  ? 'A választás mentése sikertelen.'
                  : 'Could not save your choice.',
            ),
          for (final (index, option) in story.choices.indexed)
            OutlinedButton(
              key: ValueKey('identity-story-choice-$index'),
              onPressed: _busy ? null : () => _choose(index),
              child: Text(localized(option.$1)),
            ),
        ],
      ),
    );
  }
}
