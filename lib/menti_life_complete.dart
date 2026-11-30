import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'menti_life_media_preview.dart';
import 'menti_universe.dart' show UniversePage;

enum RoomSlot {
  mantel(Alignment(-.80, -.63)),
  window(Alignment(-.17, -.46)),
  rug(Alignment(-.76, .79)),
  cabinet(Alignment(.80, .50));

  const RoomSlot(this.position);
  final Alignment position;
}

enum RoomDecor {
  starLamp('star-lamp', 'Csillaglámpa', 'Star lamp', RoomSlot.cabinet, 0),
  trailingPlant(
    'trailing-plant',
    'Futónövény',
    'Trailing plant',
    RoomSlot.window,
    0,
  ),
  mountainPicture(
    'mountain-picture',
    'Hegyi tájkép',
    'Mountain picture',
    RoomSlot.mantel,
    0,
  ),
  purpleOttoman(
    'purple-ottoman',
    'Lila puff',
    'Purple ottoman',
    RoomSlot.rug,
    0,
  ),
  ceramicOwl('ceramic-owl', 'Kerámiabagoly', 'Ceramic owl', RoomSlot.mantel, 1),
  tableRadio(
    'table-radio',
    'Asztali rádió',
    'Table radio',
    RoomSlot.cabinet,
    2,
  ),
  miniObservatory(
    'mini-observatory',
    'Kis csillagvizsgáló',
    'Mini observatory',
    RoomSlot.window,
    3,
  ),
  shortTelescope('short-telescope', 'Távcső', 'Telescope', RoomSlot.rug, 4),
  paperLantern(
    'paper-lantern',
    'Papírlámpás',
    'Paper lantern',
    RoomSlot.window,
    5,
  ),
  goldTrophy('gold-trophy', 'Aranyserleg', 'Gold trophy', RoomSlot.mantel, 6),
  mushroomTerrarium(
    'mushroom-terrarium',
    'Gombaterrárium',
    'Mushroom terrarium',
    RoomSlot.cabinet,
    7,
  ),
  woodenTrain('wooden-train', 'Favonat', 'Wooden train', RoomSlot.rug, 8);

  const RoomDecor(this.asset, this.hu, this.en, this.slot, this.events);
  final String asset, hu, en;
  final RoomSlot slot;
  final int events;

  String label(bool hungarian) => hungarian ? hu : en;

  Widget image({double? height}) => LifeMediaImage(
    'decor:$asset',
    asset: 'assets/life_complete/decor/$asset.webp',
    height: height,
    fit: BoxFit.contain,
  );
}

enum LifeActivity {
  room(Icons.weekend_outlined),
  woods(Icons.park_outlined),
  park(Icons.stars_outlined),
  games(Icons.sports_esports_outlined),
  chat(Icons.chat_bubble_outline),
  decor(Icons.chair_outlined);

  const LifeActivity(this.icon);
  final IconData icon;
}

class RoomEvent {
  const RoomEvent(this.activity, this.hu, this.en, this.taskHu, this.taskEn);
  final LifeActivity activity;
  final String hu, en, taskHu, taskEn;

  String title(bool hungarian) => hungarian ? hu : en;
  String task(bool hungarian) => hungarian ? taskHu : taskEn;

  String get scene => switch (activity) {
    LifeActivity.woods => 'forest',
    LifeActivity.park => 'observatory',
    LifeActivity.games => 'arcade',
    _ => 'home',
  };

  static int indexOn(DateTime day) =>
      DateTime.utc(
        day.year,
        day.month,
        day.day,
      ).difference(DateTime.utc(2026, 11, 30)).inDays %
      roomEvents.length;
}

const roomEvents = [
  RoomEvent(
    LifeActivity.room,
    'Lámpafény',
    'Lamplight',
    'Kapcsold fel az otthoni lámpát, és nézd meg, melyik rész lesz melegebb színű.',
    'Switch on the room lamp and see which corner grows warmer.',
  ),
  RoomEvent(
    LifeActivity.woods,
    'Első erdei nyom',
    'First woodland clue',
    'Keresd meg a jelzőtáblát, és kövesd a nyomot a térképen.',
    'Find the trail sign and follow the clue on the map.',
  ),
  RoomEvent(
    LifeActivity.park,
    'Egy pont az égen',
    'A point of light',
    'Nézz a távcsőbe, és válassz egy csillagképet.',
    'Look through the telescope and choose a constellation.',
  ),
  RoomEvent(
    LifeActivity.games,
    'Könnyű csillagok',
    'Easy stars',
    'Próbálj ki egy könnyű Csillagfutamot, és gyűjts össze egy csillagot.',
    'Try an easy Star Run and collect a star.',
  ),
  RoomEvent(
    LifeActivity.chat,
    'Játékötlet két percben',
    'A quick game idea',
    'Kérj játékötletet Mentitől a kanapén.',
    'Ask Menti for a game idea from the sofa.',
  ),
  RoomEvent(
    LifeActivity.decor,
    'Első sarok',
    'A first corner',
    'Tedd ki az egyik kezdő dekorációt, és térj vissza a szobába.',
    'Place a starter decoration and return to your room.',
  ),
  RoomEvent(
    LifeActivity.room,
    'Kacsintás',
    'A wink',
    'Érintsd meg Mentit az otthonában, és figyeld a reakcióját.',
    'Tap Menti at home and watch the reaction.',
  ),
  RoomEvent(
    LifeActivity.woods,
    'Távoli ösvény',
    'Distant trail',
    'Az erdei ösvényen keresd meg a következő állomás jelét.',
    'Find the marker for the next stop on the woodland trail.',
  ),
  RoomEvent(
    LifeActivity.park,
    'Az ég mintái',
    'Patterns overhead',
    'Nézz meg két csillagképet, és válaszd ki a kedvencedet.',
    'Explore two constellations and choose a favourite.',
  ),
  RoomEvent(
    LifeActivity.games,
    'Első ritmus',
    'First rhythm',
    'Játssz el egy mintát a Ritmus gyakorlómódjában.',
    'Play through one pattern in Rhythm practice.',
  ),
  RoomEvent(
    LifeActivity.chat,
    'Egymondatos nap',
    'A day in one sentence',
    'Írj egy mondatot a napodról, majd kérj összefoglalót.',
    'Write one sentence about your day and ask for a recap.',
  ),
  RoomEvent(
    LifeActivity.decor,
    'Kép a polcra',
    'A picture for the shelf',
    'Nézd meg a hegyi tájképet a polcon, és hagyd ott, ha tetszik.',
    'Preview the mountain picture on the shelf and keep it there if you like.',
  ),
  RoomEvent(
    LifeActivity.room,
    'Otthoni mozi',
    'At-home cinema',
    'A tévén válaszd ki az Üdvözlés jelenetet.',
    'Choose the Welcome scene on the TV.',
  ),
  RoomEvent(
    LifeActivity.woods,
    'Vissza egy tisztásra',
    'Back to a clearing',
    'Ha van korábbi állomásod, nézz vissza rá az útvonalon.',
    'Revisit a previous stop on the trail if one is available.',
  ),
  RoomEvent(
    LifeActivity.park,
    'Csendes kilátás',
    'A quiet view',
    'A csillagparkban nézz körül egy pillanatig, majd válassz egy égi pontot.',
    'Take a look around Starlight Park and pick a point in the sky.',
  ),
  RoomEvent(
    LifeActivity.games,
    'Három jel',
    'Three symbols',
    'Próbáld ki az Emlékminta háromjeles szintjét.',
    'Try the three-symbol Memory Pattern level.',
  ),
  RoomEvent(
    LifeActivity.chat,
    'Cél egy lépésben',
    'One step towards a goal',
    'Válaszd a Saját cél témát, és gondolj egy ma megtehető lépésre.',
    'Pick the Personal goal topic and think of one step you can take today.',
  ),
  RoomEvent(
    LifeActivity.decor,
    'Üres sarok',
    'An open corner',
    'Próbálj ki egy tárgyat, majd nézd meg ugyanazt a helyet üresen.',
    'Try a decoration and then see how the same space looks empty.',
  ),
  RoomEvent(
    LifeActivity.room,
    'Ablak és lámpa',
    'Window and lamp',
    'Figyeld meg az ablakot, majd hasonlítsd össze a szobát a lámpa két állapotában.',
    'Look at the window and compare the room with the lamp on and off.',
  ),
  RoomEvent(
    LifeActivity.woods,
    'Típusok az ösvényen',
    'Stops along the trail',
    'Keress egy mozgással és egy pihenéssel kapcsolatos állomást.',
    'Look for one movement stop and one rest stop.',
  ),
  RoomEvent(
    LifeActivity.park,
    'Egy új kedvenc',
    'A new favourite',
    'A távcsőben vizsgálj meg egy olyan csillagképet, amelyiket ritkán választod.',
    'Look at a constellation you rarely choose through the telescope.',
  ),
  RoomEvent(
    LifeActivity.games,
    'Második nekifutás',
    'A second run',
    'A Csillagfutamban próbáld ki egyszer a szünetet és a folytatást.',
    'Try pausing and resuming a Star Run.',
  ),
  RoomEvent(
    LifeActivity.chat,
    'Kaland a beszélgetésből',
    'From chat to trail',
    'Kérj kalandötletet, és a beszélgetésből indulj az erdőbe.',
    'Ask for an adventure and open the woods from the chat.',
  ),
  RoomEvent(
    LifeActivity.decor,
    'Növény az ablaknál',
    'Green at the window',
    'Helyezd az ablakhoz a futónövényt, és nézd meg a szoba világítását.',
    'Place the trailing plant by the window and look at the room lighting.',
  ),
  RoomEvent(
    LifeActivity.room,
    'Tárgylista',
    'Objects around you',
    'Nyisd meg a tárgylistát, és abból válaszd ki a televíziót.',
    'Open the room’s object list and choose the television from it.',
  ),
  RoomEvent(
    LifeActivity.woods,
    'A következő kanyar',
    'The next bend',
    'Válassz egy még elérhető napi kalandot az erdőben, vagy nézd meg a térképet.',
    'Pick the available daily adventure in the woods, or look at the route map.',
  ),
  RoomEvent(
    LifeActivity.park,
    'Vonalak az égen',
    'Lines in the sky',
    'Válassz egy csillagképet, és kövesd szemmel a pontjait.',
    'Pick a constellation and trace its points with your eyes.',
  ),
  RoomEvent(
    LifeActivity.games,
    'Ritmusváltás',
    'Change the tempo',
    'A Ritmusban próbáld ki a közepes szintet, ha már kényelmes az oktatómód.',
    'If practice feels comfortable, try the middle Rhythm level.',
  ),
  RoomEvent(
    LifeActivity.chat,
    'Hangnempróba',
    'Try a tone',
    'Próbálj ki másik beszélgetési stílust, és kérj ismét játékötletet.',
    'Try another conversation style and ask for a game idea again.',
  ),
  RoomEvent(
    LifeActivity.decor,
    'Szoba estéhez',
    'An evening room',
    'Válassz meleg színű fényforrást a dekorációk közül.',
    'Pick a warm-coloured light from the decorations.',
  ),
  RoomEvent(
    LifeActivity.games,
    'Négy jel',
    'Four symbols',
    'Az Emlékmintában válassz négyjelet, és figyeld a hangok sorrendjét.',
    'Choose four symbols in Memory Pattern and follow the order of the sounds.',
  ),
  RoomEvent(
    LifeActivity.room,
    'Vissza a kanapéra',
    'Back to the sofa',
    'Indulj el az ajtón át egy helyszínre, majd térj vissza Menti otthonába.',
    'Head through the door to a location, then return to Menti’s home.',
  ),
];

String roomDate(DateTime value) => value.toIso8601String().substring(0, 10);

class RoomProgress {
  const RoomProgress({
    this.decor = const {},
    this.done = const {},
    this.lastDay,
  });
  static const key = 'mennyiment_life_complete_room_v1';
  static final revision = ValueNotifier<int>(0);
  static Future<void> _queue = Future<void>.value();

  final Map<RoomSlot, RoomDecor> decor;
  final Set<int> done;
  final String? lastDay;

  bool available(RoomDecor item) => done.length >= item.events;

  factory RoomProgress.decode(Object? raw) {
    if (raw == null) return const RoomProgress();
    if (raw is! String) throw const FormatException('Invalid room');
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> ||
        data['v'] != 1 ||
        data['done'] is! List ||
        data['decor'] is! List) {
      throw const FormatException('Invalid room');
    }
    final done = <int>{};
    final decor = <RoomSlot, RoomDecor>{};
    for (final value in data['done'] as List) {
      if (value is! int || value < 0 || value >= roomEvents.length) {
        throw const FormatException('Invalid event');
      }
      done.add(value);
    }
    for (final value in data['decor'] as List) {
      final item = RoomDecor.values
          .where((item) => item.name == value)
          .firstOrNull;
      if (item == null ||
          item.events > done.length ||
          decor.containsKey(item.slot)) {
        throw const FormatException('Invalid decoration');
      }
      decor[item.slot] = item;
    }
    final day = data['lastDay'];
    if (day != null &&
        (day is! String ||
            day.length != 10 ||
            DateTime.tryParse(day)?.toIso8601String().startsWith(day) !=
                true)) {
      throw const FormatException('Invalid event date');
    }
    return RoomProgress(
      decor: Map.unmodifiable(decor),
      done: Set.unmodifiable(done),
      lastDay: day,
    );
  }

  String encode() => jsonEncode({
    'v': 1,
    'decor': decor.values.map((item) => item.name).toList(),
    'done': done.toList()..sort(),
    if (lastDay != null) 'lastDay': lastDay,
  });

  static Future<RoomProgress> read() async =>
      RoomProgress.decode((await SharedPreferences.getInstance()).get(key));

  static Future<RoomProgress> change(
    RoomProgress Function(RoomProgress) update,
  ) {
    final next = _queue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final previous = RoomProgress.decode(prefs.get(key));
      final value = update(previous);
      if (!identical(value, previous)) {
        if (!await prefs.setString(key, value.encode())) {
          throw StateError('Room save failed');
        }
        revision.value++;
      }
      return value;
    });
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  RoomProgress toggle(RoomDecor item) {
    if (!available(item)) return this;
    final next = Map<RoomSlot, RoomDecor>.of(decor);
    if (next[item.slot] == item) {
      next.remove(item.slot);
    } else {
      next[item.slot] = item;
    }
    return RoomProgress(decor: next, done: done, lastDay: lastDay);
  }

  RoomProgress complete(DateTime day) {
    final date = roomDate(day);
    if (lastDay == date) return this;
    return RoomProgress(
      decor: decor,
      done: {...done, RoomEvent.indexOn(day)},
      lastDay: date,
    );
  }
}

class RoomActivitiesPage extends StatefulWidget {
  const RoomActivitiesPage({super.key, this.onActivity, this.decorate = false});
  final void Function(LifeActivity)? onActivity;
  final bool decorate;

  @override
  State<RoomActivitiesPage> createState() => _RoomActivitiesPageState();
}

class _RoomActivitiesPageState extends State<RoomActivitiesPage> {
  RoomProgress? _profile;
  bool _failed = false, _saving = false;
  bool _opened = false;
  late final DateTime _day = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await RoomProgress.read();
      if (mounted) {
        setState(() {
          _profile = data;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save(RoomProgress Function(RoomProgress) update) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      final result = await RoomProgress.change(update);
      if (mounted) setState(() => _profile = result);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final title = widget.decorate
        ? (hu ? 'Szobadekoráció' : 'Room decor')
        : (hu ? 'Napi esemény' : 'Daily event');
    final event = roomEvents[RoomEvent.indexOn(_day)];
    final profile = _profile;
    final complete = profile?.lastDay == roomDate(_day);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: UniversePage(
        children: [
          if (_failed)
            TextButton(
              onPressed: _load,
              child: Text(
                hu
                    ? 'Hiba történt. Újrapróbálás'
                    : 'Could not save or load. Retry',
              ),
            ),
          if (profile == null && !_failed)
            const Center(child: CircularProgressIndicator()),
          if (profile != null && widget.decorate) ...[
            _ActivityLandscape(scene: 'home', decor: profile.decor.values),
            Text(
              hu
                  ? 'A kiválasztott tárgy az otthonodban jelenik meg.'
                  : 'Selected items appear in your room.',
            ),
            for (final item in RoomDecor.values)
              ListTile(
                key: ValueKey('room-decor-${item.asset}'),
                contentPadding: EdgeInsets.zero,
                leading: SizedBox(width: 54, height: 54, child: item.image()),
                title: Text(item.label(hu)),
                subtitle: Text(
                  profile.available(item)
                      ? (profile.decor[item.slot] == item
                            ? (hu ? 'A szobában' : 'In your room')
                            : (hu ? 'Elhelyezhető' : 'Available'))
                      : (hu
                            ? '${item.events} különböző napi esemény után'
                            : 'After ${item.events} different daily events'),
                ),
                trailing: Icon(
                  profile.available(item)
                      ? (profile.decor[item.slot] == item
                            ? Icons.check_circle
                            : Icons.add_circle_outline)
                      : Icons.lock_outline,
                ),
                onTap: _saving || !profile.available(item)
                    ? null
                    : () => _save((old) => old.toggle(item)),
              ),
          ],
          if (profile != null && !widget.decorate) ...[
            _ActivityLandscape(scene: event.scene),
            Row(
              children: [
                Icon(event.activity.icon, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    event.title(hu),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            Text(event.task(hu)),
            if (!complete)
              FilledButton.icon(
                key: const ValueKey('room-event-try'),
                onPressed: () {
                  setState(() => _opened = true);
                  widget.onActivity?.call(event.activity);
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(hu ? 'Kipróbálom' : 'Try this'),
              ),
            if (!complete && _opened)
              OutlinedButton(
                key: const ValueKey('room-event-complete'),
                onPressed: _saving
                    ? null
                    : () => _save((old) => old.complete(_day)),
                child: Text(hu ? 'Elvégeztem' : 'I did this'),
              ),
            if (complete)
              Text(hu ? 'Mai esemény teljesítve.' : 'Today’s event completed.'),
            Text(
              hu
                  ? '${profile.done.length} különböző eseményt próbáltál ki. Bármelyik nap kihagyható.'
                  : 'You’ve tried ${profile.done.length} different events. Take any day off.',
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityLandscape extends StatelessWidget {
  const _ActivityLandscape({required this.scene, this.decor = const []});
  final String scene;
  final Iterable<RoomDecor> decor;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: SizedBox(
      height: 184,
      child: Stack(
        fit: StackFit.expand,
        children: [
          LifeMediaImage(
            scene,
            asset: 'assets/life/$scene.webp',
            alignment: scene == 'home'
                ? const Alignment(0, -.26)
                : Alignment.center,
          ),
          for (final item in decor)
            Align(
              alignment: item.slot.position,
              child: item.image(height: item.slot == RoomSlot.rug ? 48 : 37),
            ),
        ],
      ),
    ),
  );
}
