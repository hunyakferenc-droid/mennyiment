import 'menti50_finance.dart';
import 'menti50_home.dart';
import 'menti50_progress.dart';
import 'menti50_stories.dart';
import 'menti_identity/menti_studio_page.dart';
import 'menti_life_cinema.dart';
import 'menti_life_chat.dart';
import 'menti_life_stage.dart';
import 'menti_club_store.dart';
import 'menti_universe_sound.dart';
import 'menti_universe.dart';
import 'menti_universe_scene.dart';
import 'menti_star_run.dart';
import 'menti_favorites_store.dart';
import 'dart:convert';
import 'dart:async';
import 'drink_journal.dart';
import 'journal_entry_editor.dart';
import 'journal_watch.dart';
export 'drink_journal.dart';

import 'menti_progress.dart';
import 'menti_xp_store.dart';
import 'daily_menti.dart';
import 'mai_menti.dart';
import 'menti_adventures.dart';
import 'finance_center.dart';
import 'wellbeing_journal.dart';
import 'lifestyle_insights.dart';
import 'menti_week_report.dart';
import 'personal_goals.dart';
import 'weekly_challenges.dart';
import 'savings_goals.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'menti_reactions.dart';
import 'drink_catalog.dart';
import 'avatar.dart';
import 'menti_identity/menti_identity_controller.dart';
import 'menti_character_setup.dart';
import 'menti_profile_storage.dart';
import 'statistics.dart';
import 'dashboard_v2.dart';
import 'home_widgets.dart';
import 'home_adventure_summary.dart';
import 'personal_hub.dart';
import 'menti_experience_settings.dart';
import 'menti_complete_looks.dart';
import 'menti_animation_player.dart';
import 'menti_life_events.dart';
import 'menti_home_reactions.dart';
import 'menti_animation_catalog.dart';
import 'menti_home_review_widgets.dart';
import 'menti_fitness.dart';
import 'menti_intro.dart';
import 'menti_life_complete.dart';
import 'menti_life_media_preview.dart';
import 'menti_access.dart';
import 'menti_onboarding.dart';
import 'menti_settings_page.dart';
import 'daily_menti_message.dart';
import 'menti_ui.dart';
import 'drink_journal_page.dart';
import 'menti_evolution.dart';
import 'app_language.dart';
import 'menti_design.dart';
import 'l10n/generated/app_localizations.dart';
import 'menti_motion.dart';
import 'data_backup_page.dart';
import 'data_restore.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MennyiMentApp());
}

class MennyiMentApp extends StatefulWidget {
  const MennyiMentApp({super.key, this.reviewHome = false, this.universeReview = false, this.historicalHome = false, this.animationCatalog});
  final bool reviewHome, universeReview, historicalHome;
  final Future<MentiAnimationCatalog> Function()? animationCatalog;

  @override
  State<MennyiMentApp> createState() => _MennyiMentAppState();
}

class _MennyiMentAppState extends State<MennyiMentApp> {
  final homeReactions = MentiHomeReactions();
  late final AppLanguage language;
  final access = MentiAccessSettings();
  late Future<bool> _recovery;
  int _epoch = 0;
  bool _offerIntro = false;
  Future<bool> _recoverBeforeApp() async {
    try {
      await BackupRestorer().recover();
      // Recovery must finish before any new presentation preference is read.
      try {
        _offerIntro = MentiExperienceSettings.shouldOfferIntro(await SharedPreferences.getInstance());
      } catch (_) {
        _offerIntro = false;
      }
      await language.load();
      await access.load();
      return true;
    } catch (_) {
      // Convert failure into explicit state immediately, including on retry:
      // FutureBuilder subscribes on the next frame, after async IO may finish.
      return false;
    }
  }
  void restored() {
    setState(() { _offerIntro = false; _epoch++; });
    language.load();
    access.load();
  }
  @override
  void initState() { super.initState(); language = AppLanguage(); _recovery = _recoverBeforeApp(); }
  @override
  void dispose() { homeReactions.dispose(); language.dispose(); access.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(future: _recovery, builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done || snapshot.data != true) {
        return MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(builder: (context) => Scaffold(body: SafeArea(child: Center(
            child: snapshot.connectionState == ConnectionState.done ? Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.all(24), child: Text(appStrings(context).restoreRecovery)),
              FilledButton(onPressed: () => setState(() { _recovery = _recoverBeforeApp(); }),
                child: Text(appStrings(context).restoreRetry)),
            ]) : const CircularProgressIndicator(),
          )))),
        );
      }
    return ListenableBuilder(listenable: language, builder: (context, _) => AppLanguageScope(language: language, child: MaterialApp(
      key: ValueKey(_epoch),
      builder: (context, child) => MentiAccessScope(settings: access, child: MentiIdentityScope(child: MentiExperienceScope(child: MentiMotionScope(child: CompleteLookScope(child: MentiAnimationScope(homeReactions: (!widget.historicalHome || widget.reviewHome) ? homeReactions : null, catalogLoader: widget.animationCatalog, child: UniverseSoundScope(key: ValueKey(_epoch), child: child!))))))),
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (locale, supported) => locale?.languageCode == 'en' ? const Locale('en') : const Locale('hu'),
      debugShowCheckedModeBanner: false,
      title: 'MennyiMent?',
      theme: MentiDesign.theme,
      home: MentiStartGate(onRestored: restored, child: HomePage(offerIntro: _offerIntro, historicalPreview: widget.historicalHome || (widget.reviewHome && !widget.universeReview))),
    )));
    });
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.offerIntro = false, this.historicalPreview = false});
  final bool historicalPreview;
  final bool offerIntro;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  MentiHomeReactions? _reviewHomeSession;
  final _journalRevision = ValueNotifier<int>(0);
  void Function()? _stopJournalWatch;
  bool _checkingJournal = false;
  bool _journalCheckAgain = false;

  void _notifyJournal() { if (mounted) _journalRevision.value++; }

  @override
  void dispose() {
    _reviewHomeSession?.visibility(false);
    WidgetsBinding.instance.removeObserver(this);
    _stopJournalWatch?.call();
    _journalRevision.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkExternalJournal();
  }

  Future<void> _checkExternalJournal() async {
    if (!mounted || !_journalReady) return;
    if (_checkingJournal || isLoading || _journalSaving) {
      _journalCheckAgain = true;
      return;
    }
    _checkingJournal = true;
    _journalCheckAgain = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (mounted && !_journalSaving && prefs.get(storageKey) != _journalSnapshot) {
        setState(() { _journalReady=false; _journalError="external"; });
        _notifyJournal();
      }
    } catch (_) {
      if (mounted) { setState(() { _journalReady=false; _journalError="load"; }); _notifyJournal(); }
    } finally {
      _checkingJournal=false;
      if (_journalCheckAgain && mounted && !isLoading && !_journalSaving) {
        _journalCheckAgain=false;
        _checkExternalJournal();
      }
    }
  }

  Widget _liveJournal(Widget Function() page) => ValueListenableBuilder<int>(
    valueListenable:_journalRevision, builder:(context,revision,child)=>Material(child:Column(children:[
      !_journalReady && !isLoading ? SafeArea(bottom:false,child:Padding(padding:const EdgeInsets.all(12),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Text(appStrings(context).entryStale, key:const ValueKey("journal-stale")),
          TextButton(onPressed:_journalSaving?null:loadDrinks,child:Text(appStrings(context).homeJournalRetry)),
        ]))) : const SizedBox.shrink(),
      Expanded(child:page()),
    ])));
  bool _moreExpanded = false;
  MentiMood _mentiMood = MentiMood.welcome;

int mentiMessageIndex = 0;
int mentiReaction = 0;
void updateMentiMessage(MentiMood mood) {
  if (mood == MentiMood.drinkAdded || mood == MentiMood.alcoholFreeEntry) {
    MentiLifeEvents.instance.emit(MentiLifeEvent.journalSaved);
  }
  if (!MentiExperienceScope.reactionsOf(context)) return;
  setState(() {
    _mentiMood = mood;
    if (mood == MentiMood.drinkAdded) return;
    if (mood == MentiMood.statistics) {
  mentiReaction = (mentiReaction ~/ 3) * 3 + 1;
} else if (mood == MentiMood.goals) {
  mentiReaction = (mentiReaction ~/ 3) * 3 + 2;
} else {
  mentiReaction++;
}
    mentiMessageIndex++;
    _mentiMood = mood;
  });
}
  static const storageKey = 'mennyiment_drinks_v1';
  static const customDrinksKey = 'mennyiment_custom_drinks_v1';
  // 5.4: pontok kizárólag önellenőrzésre, soha nem alkoholfogyasztásra.
  final Set<String> _reflectionDays = {};
  bool _reflectionBusy = false;
  int _totalMentiXp = 0;
  int _dailyRevision = 0;
  bool _progressLoading = true;
  bool _progressReady = false;

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  int get _reflectionXp => _totalMentiXp;
  int get _mentiLevel => MentiXpState.levelFor(_reflectionXp);

  Future<void> _loadReflections() async {
    if (!mounted) return;
    setState(() { _progressLoading = true; _progressReady = false; });
    try {
      final state = await MentiXpStore.load();
      if (!mounted) return;
      setState(() {
        _progressReady = true;
        _dailyRevision++;
        _totalMentiXp = state.xp;
        _reflectionDays
          ..clear()
          ..addAll(state.days);
      });
    } catch (error, stack) {
      debugPrint('Menti XP load failure: ${error.runtimeType}\n$stack');
    } finally {
      if (mounted) setState(() => _progressLoading = false);
    }
  }

  Future<void> _saveDailyReflection() async {
    if (_reflectionBusy) return;
    setState(() => _reflectionBusy = true);
    try {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => DailyMentiPage(
          characterName: MentiIdentityScope.of(context)?.profile.name ?? _characterName,
          assetPath: _characterAsset,
        ),
      ));
      await _loadReflections();
    } finally {
      if (mounted) setState(() => _reflectionBusy = false);
    }
  }

  final List<Drink> drinks = [];
  final List<CatalogDrink> customDrinks = [];
  final _favorites = MentiFavoritesStore();
  Set<String> get favoriteDrinks => _favorites.values;
  bool isLoading = true;
  bool _journalReady = false;
  bool _journalSaving = false;
  bool _recording = false;
  bool _pickerOpen = false;
  bool _customReady = false;
  bool _customSaving = false;
  String? _customSnapshot;
  final Map<CatalogDrink, Map<String, dynamic>> _customSources = {};
  bool _editingEntry = false;
  bool _deletingEntry = false;
  String? _journalSnapshot;
  String? _journalError;

  bool get _canWriteJournal => MentiAccessScope.adultOf(context) && !isLoading && _journalReady && !_journalSaving;


  final options = <({String name, String emoji, int ml, double percent})>[
    (name: 'Sör', emoji: '🍺', ml: 500, percent: 5),
    (name: 'Bor', emoji: '🍷', ml: 150, percent: 12),
    (name: 'Pálinka', emoji: '🥃', ml: 50, percent: 50),
    (name: 'Fröccs', emoji: '🍹', ml: 200, percent: 6),
    (name: 'Unicum', emoji: '🥃', ml: 40, percent: 40),
  ];

  late final Future<void> _initialLoad;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stopJournalWatch=watchJournal(_checkExternalJournal);
    _initialLoad = Future.wait([loadDrinks(), loadCustomDrinks(), loadFavorites(),
      _loadReflections(), _loadCharacterProfile()]).then((_) {});
  }

  Future<void> _openDataBackup() async {
    if (_journalSaving || _customSaving || _reflectionBusy || _recording ||
        _editingEntry || _deletingEntry || _pickerOpen) { return; }
    await _initialLoad;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DataBackupPage(
      onRestored: () => context.findAncestorStateOfType<_MennyiMentAppState>()?.restored(),
    )));
  }

  Future<void> loadDrinks() async {
    if (_journalSaving) return;
    setState(() { isLoading = true; _journalReady = false; });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.get(storageKey);
      if (raw != null && raw is! String) throw const FormatException('Invalid journal type');
      final saved = raw as String?;
      final decoded = saved == null ? <dynamic>[] : jsonDecode(saved);
      if (decoded is! List) throw const FormatException('Invalid journal document');
      final loaded = decoded.map((item) {
        if (item is! Map) throw const FormatException('Invalid journal record');
        return Drink.fromJson(Map<String, dynamic>.from(item));
      }).toList();
      if (!mounted) return;
      setState(() {
        drinks..clear()..addAll(loaded);
        _journalSnapshot = saved;
        _journalReady = true;
        _journalError = null;
      });
    } catch (_) {
      if (mounted) { setState(() {
        _journalError = 'load';
      }); }
    } finally {
      if (mounted) {
        setState(() => isLoading = false); _notifyJournal();
        if (_journalCheckAgain) _checkExternalJournal();
      }
    }
  }

  Future<void> loadCustomDrinks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.get(customDrinksKey);
      if (saved != null && saved is! String) throw const FormatException('Invalid custom drinks');
      final decoded = saved == null ? <dynamic>[] : jsonDecode(saved as String);
      if (decoded is! List) throw const FormatException('Invalid custom drinks');
      final sources = <CatalogDrink, Map<String, dynamic>>{};
      final loaded = decoded.map((item) {
        final data = Map<String, dynamic>.from(item as Map);
        final verified = Drink.fromJson({...data, 'time': '2000-01-01T00:00:00.000'});
        final drink = CatalogDrink(
          name: verified.name,
          category: data['category'] as String? ?? 'Saját italok',
          emoji: data['emoji'] as String,
          ml: verified.ml,
          percent: verified.percent,
        );
        sources[drink] = data;
        return drink;
      }).toList();
      if (!mounted) return;
      setState(() {
        customDrinks..clear()..addAll(loaded);
        _customSources..clear()..addAll(sources);
        _customSnapshot = saved as String?;
        _customReady = true;
      });
    } catch (_) {
      if (mounted) setState(() { _customReady = false; });
    }
  }

  Future<void> loadFavorites() async {
    await _favorites.load();
    if (mounted) setState(() {});
  }

  Future<bool> saveCustomDrinks(List<CatalogDrink> next) async {
    if (!_customReady || _customSaving) return false;
    _customSaving = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (prefs.get(customDrinksKey) != _customSnapshot) {
        _customReady = false;
        throw StateError('Custom drinks changed');
      }
      final data = next.map((drink) => _customSources[drink] ?? {
        'name': drink.name, 'category': drink.category, 'emoji': drink.emoji,
        'ml': drink.ml, 'percent': drink.percent,
      }).toList();
      final encoded = jsonEncode(data);
      if (!await prefs.setString(customDrinksKey, encoded)) throw StateError('Custom drink write failed');
      if (mounted) { setState(() {
        customDrinks..clear()..addAll(next);
        _customSnapshot = encoded;
      }); }
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(appStrings(context).journalCustomWriteError)),
        );
      }
      return false;
    } finally { _customSaving = false; }
  }

  Future<bool> _persistDrinks(List<Drink> next) async {
    if (!_canWriteJournal) return false;
    setState(() => _journalSaving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (prefs.get(storageKey) != _journalSnapshot) {
        _journalReady = false;
        throw StateError('Journal changed outside this screen');
      }
      final encoded = jsonEncode(next.map((d) => d.toJson()).toList());
      if (!await prefs.setString(storageKey, encoded)) {
        throw StateError('Journal write failed');
      }
      // SharedPreferences updates its local cache before the platform write.
      // Verify durable data before notifying any view or reporting success.
      await prefs.reload();
      if (prefs.get(storageKey) != encoded) {
        _journalReady = false;
        throw StateError('Journal changed during persistence');
      }
      if (mounted) { setState(() {
        drinks..clear()..addAll(next);
        _journalSnapshot = encoded;
        _journalError = null;
      }); }
      return true;
    } catch (_) {
      try { await (await SharedPreferences.getInstance()).reload(); }
      catch (_) { _journalReady = false; }
      if (mounted) { setState(() {
        _journalError = 'save';
      }); }
      return false;
    } finally {
      if (mounted) {
        setState(() => _journalSaving = false); _notifyJournal();
        if (_journalCheckAgain) _checkExternalJournal();
      }
    }
  }

  Future<void> showAddDrinkDialog() async {
    if (!_customReady || _customSaving) return;
    var submitted = false;
    final nameController = TextEditingController();
    final mlController = TextEditingController();
    final percentController = TextEditingController();

    final newDrink = await showDialog<CatalogDrink>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(appStrings(context).journalNewCustom),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: appStrings(context).journalDrinkName,
                  hintText: appStrings(context).journalDrinkHint,
                ),
              ),
              TextField(
                controller: mlController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: appStrings(context).journalMl,
                  hintText: '50',
                ),
              ),
              TextField(
                controller: percentController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: appStrings(context).journalPercent,
                  hintText: '50',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(appStrings(context).avatarCancel),
          ),
          FilledButton(
            onPressed: () {
              if (submitted) return;
              final name = nameController.text.trim();
              final ml = int.tryParse(mlController.text.trim());
              final percent = double.tryParse(
                percentController.text.trim().replaceAll(',', '.'),
              );
              if (name.isEmpty ||
                  ml == null ||
                  ml <= 0 ||
                  ml > 10000 ||
                  percent == null ||
                  !percent.isFinite ||
                  percent < 0 ||
                  percent > 100) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text(appStrings(context).journalInvalid)),
                );
                return;
              }
              submitted = true;
              Navigator.pop(
                dialogContext,
                CatalogDrink(
                  name: name,
                  category: 'Saját italok',
                  emoji: '🥃',
                  ml: ml,
                  percent: percent,
                ),
              );
            },
            child: Text(appStrings(context).avatarSave),
          ),
        ],
      ),
    );

    // The dialog route may still animate out; don't dispose controllers
    // before the transition has completed.
    if (newDrink == null || !mounted) return;
    await saveCustomDrinks([...customDrinks, newDrink]);
  }

  Future<void> addDrink(int index) async {
    if (!MentiAccessScope.adultOf(context)) return;
    if (!_canWriteJournal) return;
    final d = options[index];
    if (await _persistDrinks([Drink(d.name, d.ml, d.percent), ...drinks]) && mounted) {
      updateMentiMessage(MentiMood.drinkAdded);
    }
  }

  Future<void> addCatalogDrink(CatalogDrink drink) async {
    if (!MentiAccessScope.adultOf(context)) return;
    if (!_canWriteJournal) return;
    if (await _persistDrinks([Drink(drink.name, drink.ml, drink.percent), ...drinks]) && mounted) {
      updateMentiMessage(drink.percent == 0
          ? MentiMood.alcoholFreeEntry : MentiMood.drinkAdded);
    }
  }

  Future<void> editDrinkPrice(Drink drink) async {
    await _editEntry(drinks.indexOf(drink), drink, true);
  }

  Future<bool> _editEntry(int index, Drink original, bool priceOnly) async {
    if (!_canWriteJournal || _editingEntry || index<0 || index>=drinks.length ||
        !identical(drinks[index],original)) {
      return false;
    }
    _editingEntry=true;
    final expectedSnapshot=_journalSnapshot;
    try {
      return await Navigator.of(context).push<bool>(MaterialPageRoute(builder:(_)=>JournalEntryEditor(
        drink:original,priceOnly:priceOnly,onSave:(replacement) async {
          if (!mounted || !_canWriteJournal || expectedSnapshot!=_journalSnapshot ||
              index>=drinks.length || !identical(drinks[index],original)) {
            return false;
          }
          final next=List<Drink>.of(drinks); next[index]=replacement;
          final saved = await _persistDrinks(next);
          if (saved) MentiLifeEvents.instance.emit(MentiLifeEvent.journalSaved);
          return saved;
        }))) == true;
    } finally { _editingEntry=false; }
  }

  List<V2Drink> get dashboardDrinks => drinks.map((d) => V2Drink(
    name: d.name,
    time: d.time,
    grams: d.alcoholGrams,
    priceFt: d.priceFt,
  )).toList();

  String favoriteId(CatalogDrink drink) =>
      '${drink.name}|${drink.ml}|${drink.percent}';

  Iterable<StatisticsDrink> get _statisticsDrinks => drinks.map((drink) =>
    StatisticsDrink(
      name: drink.name,
      ml: drink.ml,
      percent: drink.percent,
      time: drink.time,
      priceFt: drink.priceFt,
    ),
  );

  Future<void> _openStatistics() async {
    await _checkExternalJournal();
    if (!mounted) return;
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _liveJournal(()=>StatisticsPage(
          drinks: _statisticsDrinks.toList(),
        )),
      ),
    );

    if (!mounted) return;
    updateMentiMessage(MentiMood.statistics);
  }

  bool _hubOpen = false;
  Future<void> _openPersonalHub() async {
    if (_hubOpen) return;
    _hubOpen = true;
    try {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const PersonalHubPage()));
    } finally {
      _hubOpen = false;
    }
  }

  bool _navigationBusy = false;

  Future<void> _navigateHome(int index) async {
    if (_navigationBusy || index == 0) return;
    _navigationBusy = true;
    try {
      switch (index) {
        case 1: await _openJournal(); break;
        case 2: await _openLifestyleInsights(); break;
        case 3: await _openMentiProgress(); break;
      }
    } finally {
      _navigationBusy = false;
    }
  }

  bool _journalRouteOpen = false;

  Future<void> _openJournal() async {
    if (_journalRouteOpen) return;
    _journalRouteOpen = true;
    try {
      await _checkExternalJournal();
      if (!mounted || !MentiAccessScope.adultOf(context)) return;
      if (isLoading || !_journalReady) return;
      final add = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => _liveJournal(() => DrinkJournalPage(
          drinks: drinks,
          hasSavedJournal: _journalSnapshot != null,
          canEdit: _canWriteJournal,
          onEdit: _editEntry,
        )),
      ));
      if (mounted && add == true) await _openDrinkPicker();
    } finally {
      _journalRouteOpen = false;
    }
  }

  Future<void> _openDashboard() async {
    await _checkExternalJournal();
    if (!mounted) return;
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _liveJournal(()=>DashboardV2Page(drinks: dashboardDrinks)),
      ),
    );

    if (!mounted) return;
    updateMentiMessage(MentiMood.goals);
  }

  Future<void> _openAdventures() async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) =>
      MentiAdventuresPage(onWellbeing: _openWellbeingJournal, onGoals: _openPersonalGoals)));
    if (mounted) setState(() => _dailyRevision++);
  }

  Future<void> _openWellbeingJournal() async {
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => const WellbeingJournalPage(),
    ));
    if (mounted) setState(() => _dailyRevision++);
  }

  Future<void> _openLifestyleInsights() async {
    await _checkExternalJournal();
    if (!mounted) return;
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => LifestyleInsightsPage(drinks: drinks.map((d) => InsightDrink(
        time: d.time, grams: d.alcoholGrams, priceFt: d.priceFt,
      )).toList()),
    ));
  }

  void _openMentiWeekReport() {
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => MentiWeekReportPage(drinks: drinks.map((d) => MentiWeekDrink(
        time: d.time, grams: d.alcoholGrams, priceFt: d.priceFt,
      )).toList()),
    ));
  }

  Future<void> _openPersonalGoals() async {
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => PersonalGoalsPage(
        drinks: drinks.map((d) => PersonalGoalDrink(
          time: d.time, priceFt: d.priceFt,
        )).toList(),
      ),
    ));
    if (mounted) setState(() => _dailyRevision++);
  }

  Future<void> _openSavingsGoals() async {
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => SavingsGoalsPage(drinks: drinks.map((d) =>
        SavingsDrink(time: d.time, priceFt: d.priceFt)).toList()),
    ));
    if (mounted) setState(() => _dailyRevision++);
  }

  Future<void> _openFinanceCenter() async {
    await _checkExternalJournal();
    if (!mounted) return;
    if (!MentiAccessScope.adultOf(context)) return;
    if (isLoading || !_journalReady) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _liveJournal(()=>FinanceCenterPage(drinks: dashboardDrinks)),
    ));
  }

  Future<void> _openMentiProgress() async {
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => const MentiProgressPage(),
    ));
    if (mounted) {
      await _loadReflections();
      await _loadCharacterProfile();
    }
  }

  String _characterAsset = 'assets/images/menti_outfits/alap.png';
  String _characterName = 'Menti';
  String _characterAccessory = 'Nincs';
  String _characterAura = 'Narancs';

  Future<void> _loadCharacterProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await MentiProfileStorage.migrate(prefs);
      if (!mounted) return;
      setState(() {
        _characterAsset = MentiProfileStorage.assetPath(prefs);
        _characterName = prefs.getString(MentiCharacterProfile.nameKey) ?? 'Menti';
        _characterAccessory = prefs.getString(MentiCharacterProfile.accessoryKey) ?? 'Nincs';
        _characterAura = prefs.getString(MentiCharacterProfile.auraKey) ?? 'Narancs';
      });
    } catch (error) {
      debugPrint('Menti-karakter betöltési hiba: $error');
    }
  }

  Future<void> _openIdentityFinance({bool addFirst = false, bool weekend = false}) async {
    await _checkExternalJournal();
    if (!mounted || !MentiAccessScope.adultOf(context) || !_journalReady) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _liveJournal(() => MentiFinance50(
        drinks: drinks, addFirst: addFirst, weekend: weekend,
        onCheckIn: _saveDailyReflection, onSavings: _openSavingsGoals,
        onGoals: _openPersonalGoals, onStories: _openStories,
      )),
    ));
  }

  void _openStories() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const MentiStoriesPage(),
  ));

  void _openStudio() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const MentiStudioPage(layered: true),
  ));

  void _openIdentityProgress() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const MentiIdentityProgressPage(),
  ));

  Future<void> _openCharacterSetup() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const CompleteLooksPage()));
    if (mounted) await _loadReflections();
  }

  void _openAvatar() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarPage()));
  }

  static const Color _mint = Color(0xFFFF9E2C);
  static const Color _panel = Color(0xFF21182B);
  static const Color _muted = Color(0xFFD0C1D2);

  Widget _panelCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: _panel,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
    ),
    child: child,
  );

  // A meglévő Drink JSON-formátum változatlan marad.
  Future<void> _recordCatalogDrink(CatalogDrink catalog) async {
    if (!_canWriteJournal || _recording) return;
    _recording = true;
    try {
    final result = await showModalBottomSheet<Drink>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _panel,
      builder: (_) => _DrinkDetailsSheet(drink: catalog),
    );
    if (!mounted || result == null) return;
    if (!await _persistDrinks([result, ...drinks])) return;
    if (!mounted) return;
    updateMentiMessage(result.percent == 0
        ? MentiMood.alcoholFreeEntry : MentiMood.drinkAdded);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(appStrings(context).journalSaved(
          catalogDrinkLabel(result.name, appStrings(context)),
        )),
        action: SnackBarAction(
          label: appStrings(context).journal,
          onPressed: _openJournal,
        ),
        actionOverflowThreshold: 0.20,
      ),
    );
    } finally { _recording = false; }
  }

  Future<void> _openDrinkPicker() async {
    if (!MentiAccessScope.adultOf(context)) return;
    if (!_canWriteJournal || _pickerOpen || _recording || _favorites.saving) return;
    _pickerOpen = true;
    try {
    await loadFavorites();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true, showDragHandle: true,
      backgroundColor: _panel,
      builder: (sheetContext) => SafeArea(child: FractionallySizedBox(
        heightFactor: 0.80,
        child: StatefulBuilder(builder: (context, refresh) {
          final favorites = drinkCatalog.where((d) => favoriteDrinks.contains(favoriteId(d))).toList();
          final catalog = [...favorites, ...drinkCatalog.where((d) => !favoriteDrinks.contains(favoriteId(d)))];
          return Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Align(alignment: Alignment.centerLeft,
                child: Text(appStrings(context).journalAddTitle, style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)))),
            Expanded(child: ListView(children: [
              if (!_favorites.ready) Padding(padding: const EdgeInsets.all(16), child: Text(appStrings(context).journalFavoritesUnavailable)),
              if (favorites.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                child: Text(appStrings(context).journalFavorites, style: TextStyle(color: _mint, fontWeight: FontWeight.bold))),
              ...catalog.map((drink) => ListTile(
                leading: Text(drink.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(catalogDrinkLabel(drink.name,appStrings(context))),
                subtitle: Text('${drink.ml} ml  •  ${drink.percent}%'),
                trailing: IconButton(
                  tooltip: appStrings(context).journalFavorite,
                  isSelected: favoriteDrinks.contains(favoriteId(drink)),
                  icon: Icon(favoriteDrinks.contains(favoriteId(drink)) ? Icons.star : Icons.star_border,
                    color: Colors.amber),
                  key: ValueKey('journal-favorite-${favoriteId(drink)}'),
                  onPressed: !_favorites.ready || _favorites.saving ? null : () async {
                    if (_favorites.saving) return;
                    final operation = _favorites.toggle(favoriteId(drink));
                    refresh(() {});
                    final saved = await operation;
                    if (!mounted) return;
                    setState(() {});
                    if (sheetContext.mounted) refresh(() {});
                    if (!saved) { ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text(appStrings(this.context).journalFavoritesWriteError))); }
                  },
                ),
                onTap: !_canWriteJournal ? null : () {
                  if (_recording) return;
                  Navigator.pop(sheetContext);
                  _recordCatalogDrink(drink);
                },
              )),
              const Divider(),
              Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text(appStrings(context).journalCustoms, style: TextStyle(color: _mint, fontWeight: FontWeight.bold))),
              ...customDrinks.map((drink) => ListTile(
                leading: Text(drink.emoji, style: const TextStyle(fontSize: 26)),
                title: Text(drink.name),
                subtitle: Text('${drink.ml} ml  •  ${drink.percent}%'),
                trailing: IconButton(tooltip: appStrings(context).journalDeleteCustom, icon: const Icon(Icons.delete_outline),
                  onPressed: !_customReady || _customSaving ? null : () async {
                    await saveCustomDrinks(List<CatalogDrink>.of(customDrinks)..remove(drink));
                    if (context.mounted) refresh(() {});
                  }),
                onTap: !_canWriteJournal ? null : () {
                  if (_recording) return;
                  Navigator.pop(sheetContext);
                  _recordCatalogDrink(drink);
                },
              )),
              if (!_customReady) Padding(padding: const EdgeInsets.all(16),
                child: Text(appStrings(context).journalCustomReadError)),
              Padding(padding: const EdgeInsets.all(16), child: OutlinedButton.icon(
                onPressed: !_customReady || _customSaving ? null : () async {
                  Navigator.pop(sheetContext);
                  await showAddDrinkDialog();
                  if (mounted) _openDrinkPicker();
                }, icon: const Icon(Icons.add), label: Text(appStrings(context).journalCreateCustom))),
            ])),
          ]);
        }),
      )),
    );
    } finally { _pickerOpen = false; }
  }

  Future<void> _deleteEntry(Drink drink) async {
    if (!_canWriteJournal || _deletingEntry) return;
    _deletingEntry = true;
    try {
    var submitted = false;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(appStrings(context).journalDeleteTitle),
      content: Text(appStrings(context).journalDeleteBody(catalogDrinkLabel(drink.name, appStrings(context)))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(appStrings(context).avatarCancel)),
        FilledButton(onPressed: () {
          if (submitted) return;
          submitted = true;
          Navigator.pop(ctx, true);
        }, child: Text(appStrings(context).journalDelete)),
      ],
    ));
    if (confirmed != true || !mounted) return;
    await _persistDrinks(List<Drink>.of(drinks)..remove(drink));
    } finally { _deletingEntry = false; }
  }

  Widget _recentEntry(Drink drink) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(backgroundColor: const Color(0xFF392447),
      child: const Icon(Icons.local_bar_rounded, color: _mint)),
    title: Text(catalogDrinkLabel(drink.name, appStrings(context)), style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text('${DateFormat.yMMMd(appStrings(context).localeName).add_Hm().format(drink.time.toLocal())}  •  '
      '${NumberFormat.decimalPattern(appStrings(context).localeName).format(drink.ml)} ml  •  '
      '${NumberFormat('0.0', appStrings(context).localeName).format(drink.alcoholGrams)} g'),
    trailing: PopupMenuButton<String>(
      tooltip: appStrings(context).homeRecordActions,
      onSelected: (value) {
        if (value == 'edit') { _editEntry(drinks.indexOf(drink),drink,false); }
        if (value == 'price') { editDrinkPrice(drink); }
        if (value == 'delete') { _deleteEntry(drink); }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem(value: 'edit', child: Text(appStrings(context).entryEdit)),
        PopupMenuItem(value: 'price', child: Text(drink.priceFt == null ? appStrings(context).homeEnterPrice : appStrings(context).homeEditPrice(localeCurrency(drink.priceFt!, Localizations.localeOf(context).languageCode)))),
        PopupMenuItem(value: 'delete', child: Text(appStrings(context).homeDeleteEntry)),
      ],
    ),
  );

  int _universeTab = 0;
  int _homeReturns = 0;
  Future<int?>? _mapProgress;

  Future<int?> _readMapProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final week = MentiClubStore.decodeForKey(
        MentiClubStore.adventureWeekKey, prefs.get(MentiClubStore.adventureWeekKey),
      ).days.length;
      final journey = MentiClubStore.decodeForKey(
        MentiClubStore.journeyKey, prefs.get(MentiClubStore.journeyKey),
      ).days.length;
      return week < 7 ? week : week + journey;
    } catch (_) {
      return null;
    }
  }

  void _openLifeChat() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => MentiLifeChat(
      onPlay: () => _goTo(3),
      onJourney: () => _openUniversePlace(UniversePlace.forest),
    ),
  ));

  void _openRoomCinema() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const LifeCinema(),
  ));

  void _openRoomDecor() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const RoomActivitiesPage(decorate: true),
  ));

  void _openRoomEvents() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => RoomActivitiesPage(onActivity: _openEventActivity),
  ));

  void _openEventActivity(LifeActivity activity) {
    switch (activity) {
      case LifeActivity.room:
        final hu = appStrings(context).localeName == 'hu';
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(UniversePlace.home.title(context))),
            body: UniverseVisit(
              place: UniversePlace.home, home: true, onChat: _openLifeChat,
              actions: const [],
              roomObjects: [
                LifeHotspot('event-room-tv', const Alignment(.99, .04), Icons.tv,
                  hu ? 'Televízió és jelenetek' : 'TV and scenes', _openRoomCinema),
                LifeHotspot('event-room-door', const Alignment(.99, -.94), Icons.door_front_door_outlined,
                  hu ? 'Ajtó az erdőbe' : 'Door to the woods', () => _openUniversePlace(UniversePlace.forest)),
              ],
            ),
          ),
        ));
      case LifeActivity.woods: _openUniversePlace(UniversePlace.forest);
      case LifeActivity.park: _openUniversePlace(UniversePlace.observatory);
      case LifeActivity.games: _openUniversePlace(UniversePlace.arcade);
      case LifeActivity.chat: _openLifeChat();
      case LifeActivity.decor: _openRoomDecor();
    }
  }

  void _goTo(int index) {
    if (_universeTab == index) return;
    setState(() {
      _universeTab = index;
      if (index == 0) _homeReturns++;
      if (index == 1) _mapProgress = _readMapProgress();
    });
    if (index == 0) _loadReflections();
  }

  Future<void> _openUniversePlace(UniversePlace place) async {
    if (place == UniversePlace.home) {
      _goTo(0);
      return;
    }
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    final content = switch (place) {
      UniversePlace.forest => [
        const MaiMenti(name: 'Menti', character: SizedBox.shrink(), view: MaiMentiView.journey),
        UniverseAction(icon: Icons.hiking, title: s.adventureTitle, onTap: _openAdventures),
      ],
      UniversePlace.observatory => [
        UniverseAction(icon: Icons.favorite_outline, title: s.adventureOpenWellbeing, onTap: _openWellbeingJournal),
        UniverseAction(icon: Icons.edit_note, title: s.dailyMood, onTap: _progressReady && !_reflectionBusy ? _saveDailyReflection : null),
      ],
      UniversePlace.arcade => [
        UniverseAction(icon: Icons.auto_awesome, title: hu ? 'Csillagfutam' : 'Star Run',
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MentiStarRun()))),
        const MaiMenti(name: 'Menti', character: SizedBox.shrink(), view: MaiMentiView.arcade),
      ],
      UniversePlace.home => <Widget>[],
    };
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(place.title(context))),
        body: UniverseVisit(place: place, actions: content),
      ),
    ));
    if (mounted && _universeTab == 1) {
      setState(() { _mapProgress = _readMapProgress(); });
    }
  }

  void _settings() => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => MentiSettingsPage(onOpenBackup: _openDataBackup),
  ));

  Widget _universeDiarySummary(BuildContext context) {
    final s = appStrings(context);
    final now = DateTime.now();
    final start = StatisticsRange.day(now);
    final day = StatisticsSummary(
      _statisticsDrinks,
      StatisticsRange(start, StatisticsRange.addDays(start, 1)),
      now,
    );
    final week = StatisticsSummary(
      _statisticsDrinks,
      StatisticsRange.forPeriod(StatisticsPeriod.week, now),
      now,
    );
    final hu = s.localeName == 'hu';
    return MentiPanel(child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.visualTodayEntries(day.items.length),
          style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text('${s.homeTodaySpending} · ${localeCurrency(day.knownCostFt, s.localeName)}'),
        const SizedBox(height: 10),
        Text(hu ? 'Ezen a héten rögzítve' : 'Recorded this week',
          style: Theme.of(context).textTheme.titleMedium),
        Text(localeCurrency(week.knownCostFt, s.localeName)),
        if (week.missingPriceCount > 0)
          Text(hu
              ? '${week.missingPriceCount} heti tételhez nincs ár.'
              : '${week.missingPriceCount} entries this week have no price.'),
      ],
    ));
  }

  Widget _buildUniverse(BuildContext context) {
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    final adult = MentiAccessScope.adultOf(context);
    final experience = MentiExperienceScope.of(context);
    final session = MentiAnimationScope.of(context)?.home;
    _reviewHomeSession = session;
    final route = ModalRoute.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_reviewHomeSession, session)) {
        session?.visibility(_universeTab == 0 && (route?.isCurrent ?? true));
      }
    });
    final page = switch (_universeTab) {
      1 => FutureBuilder<int?>(
        future: _mapProgress,
        builder: (_, snapshot) => LifeWorldMap(open: _openUniversePlace, progress: snapshot.data,
          destinations: [
            UniverseAction(icon: Icons.checkroom_outlined, title: 'Menti Studio', onTap: _openStudio),
            if (adult) UniverseAction(icon: Icons.account_balance_wallet_outlined,
              title: hu ? 'Menti Pénzügy' : 'Menti Finance', onTap: _journalReady ? _openIdentityFinance : null),
            UniverseAction(key: const ValueKey('identity-open-club'), icon: Icons.menu_book_outlined, title: 'Menti Club',
              subtitle: hu ? 'Történetek · offline' : 'Stories · offline', onTap: _openStories),
            UniverseAction(icon: Icons.fitness_center, title: 'Menti Fitness',
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MentiFitnessClub()))),
            UniverseAction(icon: Icons.forest_outlined, title: 'Menti Adventure', onTap: _openAdventures),
          ]),
      ),
      2 => UniversePage(children: [
        if (adult && _journalReady && _journalSnapshot != null)
          _universeDiarySummary(context),
        if (adult)
          UniverseAction(key: const ValueKey('universe-diary-open'), icon: Icons.calendar_month_outlined,
            title: s.journal, onTap: _journalReady ? _openJournal : null),
        UniverseAction(icon: Icons.favorite_outline, title: s.adventureOpenWellbeing, onTap: _openWellbeingJournal),
        if (adult) ...[
          UniverseAction(icon: Icons.insights_outlined, title: s.statisticsNav, onTap: _journalReady ? _openStatistics : null),
          UniverseAction(icon: Icons.payments_outlined,
            title: hu ? 'Kiadások és célok' : 'Spending and goals',
            onTap: _journalReady ? _openIdentityFinance : null),
          UniverseAction(icon: Icons.account_balance_wallet_outlined, title: s.financeCenter, onTap: _journalReady ? _openFinanceCenter : null),
          UniverseAction(key: const ValueKey('nav-insights'), icon: Icons.auto_graph, title: s.insights, onTap: _journalReady ? _openLifestyleInsights : null),
          UniverseAction(icon: Icons.savings_outlined, title: s.uiMySavingsGoals, onTap: _journalReady ? _openSavingsGoals : null),
          UniverseAction(icon: Icons.flag_outlined, title: s.goals, onTap: _journalReady ? _openDashboard : null),
          UniverseAction(icon: Icons.track_changes, title: s.personalGoals, onTap: _journalReady ? _openPersonalGoals : null),
          UniverseAction(icon: Icons.view_week_outlined, title: s.weeklyReport, onTap: _journalReady ? _openMentiWeekReport : null),
          if (!_journalReady && !isLoading)
            TextButton(onPressed: _journalSaving ? null : loadDrinks, child: Text(s.homeJournalRetry)),
        ],
      ]),
      3 => UniverseVisit(place: UniversePlace.arcade, actions: [
        UniverseAction(key: const ValueKey('universe-star-run'), icon: Icons.auto_awesome,
          title: hu ? 'Csillagfutam' : 'Star Run',
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MentiStarRun()))),
        const MaiMenti(name: 'Menti', character: SizedBox.shrink(), view: MaiMentiView.arcade),
        UniverseAction(icon: Icons.fitness_center, title: s.fitnessTitle,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MentiFitnessClub()))),
      ]),
      4 => UniversePage(children: [
        UniverseAction(icon: Icons.face_retouching_natural, title: 'Menti Studio', onTap: _openStudio),
        UniverseAction(icon: Icons.verified_outlined, title: hu ? 'Szintek és jelvények' : 'Levels and badges',
          onTap: _openIdentityProgress),
        UniverseAction(icon: Icons.checkroom_outlined, title: hu ? 'Ruhatár' : 'Wardrobe', onTap: _openCharacterSetup),
        UniverseAction(icon: Icons.auto_awesome, title: s.mentiProgress, onTap: _openMentiProgress),
        UniverseAction(key: const ValueKey('open-personal-hub'), icon: Icons.dashboard_outlined, title: s.hubTitle, onTap: _openPersonalHub),
        UniverseAction(icon: Icons.person_outline, title: s.profile, onTap: _openAvatar),
        UniverseAction(icon: Icons.flag_circle_outlined, title: s.hubChallenges,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WeeklyChallengesPage()))),
        UniverseAction(icon: Icons.settings_outlined, title: s.experienceSettings, onTap: _settings),
        UniverseAction(icon: Icons.backup_outlined, title: s.backupTitle, onTap: _openDataBackup),
      ]),
      _ => UniverseVisit(
        place: UniversePlace.home,
        home: true,
        returning: _homeReturns > 0,
        introduction: hu ? 'Több mint egy italnapló. Egy jobb élet kezdete.'
          : 'More than a drinks diary. The start of a better life.',
        onChat: _openLifeChat,
        roomObjects: [
          LifeHotspot('room-shelf', const Alignment(-.97, -.82), Icons.workspace_premium,
            hu ? 'Emlékpolc' : 'Memory shelf', _openMentiProgress),
          LifeHotspot('room-sofa', const Alignment(-.80, .25), Icons.weekend_outlined,
            hu ? 'Beszélgetés a kanapén' : 'Chat on the sofa', _openLifeChat),
          LifeHotspot('room-calendar', const Alignment(.23, -.88), Icons.event_outlined,
            hu ? 'Napi esemény' : 'Daily event', _openRoomEvents),
          LifeHotspot('room-door', const Alignment(.99, -.94), Icons.door_front_door_outlined,
            hu ? 'Ajtó a világba' : 'Door to the world', () => _goTo(1)),
          LifeHotspot('room-wardrobe', const Alignment(.53, -.32), Icons.checkroom,
            hu ? 'Ruhásszekrény' : 'Wardrobe', _openCharacterSetup),
          LifeHotspot('room-mirror', const Alignment(.94, -.55), Icons.face_retouching_natural,
            hu ? 'Tükör · Menti Studio' : 'Mirror · Menti Studio', _openStudio),
          LifeHotspot('room-tv', const Alignment(.99, .04), Icons.tv,
            hu ? 'Televízió és jelenetek' : 'TV and scenes', _openRoomCinema),
          LifeHotspot('room-console', const Alignment(.70, .58), Icons.sports_esports,
            hu ? 'Játékkonzol' : 'Game console', () => _goTo(3)),
          LifeHotspot('room-decor', const Alignment(-.92, .64), Icons.chair_outlined,
            hu ? 'Szobadekoráció' : 'Room decor', _openRoomDecor),
          if (adult && _journalReady)
            LifeHotspot('room-savings', const Alignment(.99, .92), Icons.savings_outlined,
              hu ? 'Persely és megtakarítások' : 'Piggy bank and savings', _openSavingsGoals),
        ],
        name: MentiIdentityScope.of(context)?.profile.name ?? _characterName,
        actions: [
          if (adult) Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.icon(
              key: const ValueKey('home-primary-log'),
              onPressed: _canWriteJournal ? _openDrinkPicker : null,
              icon: const Icon(Icons.add), label: Text(s.visualAdd),
            ),
            OutlinedButton.icon(
              key: const ValueKey('identity-add-expense'),
              onPressed: _journalReady ? () => _openIdentityFinance(addFirst: true) : null,
              icon: const Icon(Icons.payments_outlined),
              label: Text(hu ? 'Kiadás rögzítése' : 'Log an expense'),
            ),
          ]),
          MentiIdentityDashboard(
            drinks: drinks, adult: adult, refresh: _dailyRevision,
            onDaily: _openRoomEvents, onProgress: _openIdentityProgress, onStudio: _openStudio,
            onFinance: adult && _journalReady ? _openIdentityFinance : null,
            onWeekend: adult && _journalReady ? () => _openIdentityFinance(weekend: true) : null,
          ),
          if (widget.offerIntro && experience != null && experience.ready && !experience.introSeen)
            UniverseAction(key: const ValueKey('open-intro-invite'), icon: Icons.waving_hand_outlined,
              title: s.experienceIntroOpen, onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const MentiIntroPage()))),
          if (adult && _journalError != null)
            Column(children: [
              Text(s.homeJournalUnavailable, key: const ValueKey('journal-error')),
              TextButton(onPressed: _journalSaving || isLoading ? null : loadDrinks, child: Text(s.homeJournalRetry)),
            ]),
          if (adult && _journalReady && _journalSnapshot == null)
            Text(s.hubMissing, key: const ValueKey('home-journal-missing')),
          UniverseAction(
            icon: UniversePlace.forest.icon,
            tint: UniversePlace.forest.palette(true).$3,
            title: UniversePlace.forest.title(context),
            onTap: () => _openUniversePlace(UniversePlace.forest),
          ),
          const MaiMenti(name: 'Menti', character: SizedBox.shrink(), view: MaiMentiView.journey),
          if (_progressReady)
            UniverseAction(
              icon: Icons.workspace_premium_outlined,
              title: s.evolutionLevel(_mentiLevel),
              subtitle: '$_reflectionXp XP',
              onTap: _openMentiProgress,
            ),
          if (_progressReady)
            DailyMentiMiniCard(key: const ValueKey('daily-menti-mini-card'), refreshToken: _dailyRevision,
              onOpenDaily: _saveDailyReflection, onOpenHub: _openPersonalHub),
        ],
      ),
    };
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(fit: BoxFit.scaleDown, child: Text('MennyiMent', style: TextStyle(fontWeight: FontWeight.w800))),
        actions: [
          if (adult) IconButton(
            tooltip: s.visualAdd,
            onPressed: _canWriteJournal ? _openDrinkPicker : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
          const LanguageMenu(),
          PopupMenuButton<String>(
            key: const ValueKey('home-menu'),
            tooltip: s.avatarMore,
            onSelected: (action) {
              if (action == 'backup') _openDataBackup();
              if (action == 'settings') _settings();
              if (action == 'media-preview') {
                Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LifeMediaPreviewPage()));
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(key: const ValueKey('open-data-backup'), value: 'backup', child: Text(s.backupTitle)),
              PopupMenuItem(key: const ValueKey('open-menti-settings'), value: 'settings', child: Text(s.experienceSettings)),
              if (lifeMediaReview)
                PopupMenuItem(value: 'media-preview', child: Text(hu ? 'Környezeti média előnézete' : 'Environment media preview')),
            ],
          ),
        ],
      ),
      body: KeyedSubtree(key: ValueKey(_universeTab), child: page),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _universeTab,
        labelBehavior: MediaQuery.textScalerOf(context).scale(16) > 20
            ? NavigationDestinationLabelBehavior.alwaysHide
            : NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: _goTo,
        destinations: [
          NavigationDestination(key: const ValueKey('nav-home'), icon: const Icon(Icons.home_rounded), label: s.home),
          NavigationDestination(key: const ValueKey('nav-world'), icon: const Icon(Icons.explore_outlined), label: hu ? 'Világ' : 'World'),
          NavigationDestination(key: const ValueKey('nav-journal'), icon: const Icon(Icons.calendar_month_outlined), label: s.journal),
          NavigationDestination(key: const ValueKey('nav-games'), icon: const Icon(Icons.sports_esports_outlined), label: hu ? 'Játék' : 'Play'),
          NavigationDestination(key: const ValueKey('nav-menti'), icon: const Icon(Icons.person_outline), label: hu ? 'Én' : 'Me'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      widget.historicalPreview ? _buildHistoricalPreview(context) : _buildUniverse(context);

  Widget _buildHistoricalPreview(BuildContext context) {
    final strings = appStrings(context);
    final experience = MentiExperienceScope.of(context);
    final adult = MentiAccessScope.adultOf(context);
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final today = drinks.where((d) => d.time.year == now.year &&
        d.time.month == now.month && d.time.day == now.day).toList();
    final monthly = drinks.where((d) => d.time.year == now.year &&
        d.time.month == now.month).toList();
    final monthlyCost = monthly.fold<double>(0, (sum, d) => sum + (d.priceFt ?? 0));
    final monthlyUnknown = monthly.where((d) => d.priceFt == null).length;
    final todayCost = today.fold<double>(0, (sum, d) => sum + (d.priceFt ?? 0));
    final recent = drinks.toList()..sort((a, b) => b.time.compareTo(a.time));
    final weekStart = MentiXpStore.weekStart(now);
    final weekEnd = MentiXpStore.weekEnd(now);
    final loggedWeekDays = drinks
        .where((d) => !d.time.isBefore(weekStart) && d.time.isBefore(weekEnd))
        .map((d) => DateTime(d.time.year, d.time.month, d.time.day))
        .toSet().length;
    final todayUnknown = today.where((d) => d.priceFt == null).length;
    final width = MediaQuery.sizeOf(context).width;
    final homeSession = MentiAnimationScope.of(context)?.home;
    _reviewHomeSession = homeSession;
    final homeRoute = ModalRoute.of(context);
    final showMaiMenti = maiMentiEnabled && homeSession != null;
    if (homeSession != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(_reviewHomeSession, homeSession)) {
          homeSession.visibility(homeRoute?.isCurrent ?? true);
        }
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(fit:BoxFit.scaleDown,child:Text('MennyiMent?',
            style:TextStyle(fontWeight:FontWeight.w800))),
        actions:[
          const LanguageMenu(),
          PopupMenuButton<String>(key:const ValueKey('home-menu'),tooltip:strings.avatarMore,
            onSelected:(action) {
              if(action=='backup') _openDataBackup();
              if(action=='settings') Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>MentiSettingsPage(onOpenBackup: _openDataBackup)));
              if(action=='profile') _openAvatar();
            },itemBuilder:(_)=>[
              PopupMenuItem(value:'profile',child:Text(strings.profile)),
              PopupMenuItem(key:const ValueKey('open-data-backup'),value:'backup',child:Text(strings.backupTitle)),
              PopupMenuItem(key:const ValueKey('open-menti-settings'),value:'settings',child:Text(strings.experienceSettings)),
            ]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        labelBehavior: MediaQuery.textScalerOf(context).scale(16) > 20
            ? NavigationDestinationLabelBehavior.alwaysHide
            : NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: _navigateHome,
        destinations: [
          NavigationDestination(key: const ValueKey('nav-home'), icon: Icon(Icons.home_rounded), label: appStrings(context).home),
          NavigationDestination(key: const ValueKey('nav-journal'), enabled: adult && _journalReady, icon: Icon(Icons.calendar_month_outlined), label: appStrings(context).journal),
          NavigationDestination(key: const ValueKey('nav-insights'), enabled: adult && _journalReady, icon: Icon(Icons.insights_rounded), label: appStrings(context).insights),
          NavigationDestination(key: const ValueKey('nav-menti'), icon: Icon(Icons.face_rounded), label: appStrings(context).menti),
        ],
      ),
      body: SafeArea(top: false, child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: width < 380 ? 14 : 20,
                vertical: 16),
            children: [
              if (!showMaiMenti) Text(strings.homeEyebrow,
                  style: TextStyle(color: _mint, fontSize: 11,
                      fontWeight: FontWeight.w700, letterSpacing: 1.1)),
              const SizedBox(height: 12),
              if (adult) FilledButton.icon(
                key: const ValueKey('home-primary-log'),
                onPressed: _canWriteJournal ? _openDrinkPicker : null,
                icon: const Icon(Icons.add_circle_outline),
                label: Text(strings.visualAdd,
                    style: TextStyle(fontWeight: FontWeight.w800)),
                style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: const Color(0xFF150D1C),
                    minimumSize: const Size(double.infinity, 54)),
              ),
              const SizedBox(height: 12),
              if (showMaiMenti)
                MaiMenti(
                  name: MentiIdentityScope.of(context)?.profile.name ?? _characterName,
                  character: MentiEvolution(
                    key: const ValueKey('home-menti'),
                    assetPath: _characterAsset,
                    reaction: mentiReaction,
                    level: _mentiLevel,
                    size: 68,
                  ),
                )
              else if (_progressReady) HomeMentiCard(
                character: Stack(alignment: Alignment.topRight, children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(
                            color: (_characterAura == 'Menta'
                                ? const Color(0xFF76E4B8)
                                : _characterAura == 'Lila'
                                  ? const Color(0xFFAB71E8)
                                  : const Color(0xFFFF9E2C)).withValues(alpha: .18),
                            blurRadius: 28,
                          )],
                        ),
                        child: MentiEvolution(
                          key: const ValueKey('home-menti'),
                          onTap: MentiAnimationScope.of(context)?.home == null ? null : () => MentiAnimationScope.of(context)?.home?.requestWink(),
                          assetPath: _characterAsset,
                          reaction: mentiReaction,
                          visualReaction: mentiReaction == 0 ? null :
                            _mentiMood == MentiMood.drinkAdded ? 'focused' : 'personality',
                          level: _mentiLevel,
                          size: width < 380 ? 120 : 140,
                        ),
                      ),
                      if (MentiIdentityScope.of(context) == null && _characterAccessory != 'Nincs')
                        Text(switch (_characterAccessory) {
                          'Korona' => '👑', 'Napszemüveg' => '🕶️',
                          'Bulikalap' => '🎉', 'Csillag' => '⭐', _ => '',
                        }, style: const TextStyle(fontSize: 25)),
                    ]),
                reactionToken: mentiReaction,
                name: MentiIdentityScope.of(context)?.profile.name ?? _characterName,
                xp: _reflectionXp,
                message: MentiReactions.message(_mentiMood,
                  index: mentiMessageIndex, locale: locale),
                checkedToday: _reflectionDays.contains(_dateKey(now)),
                busy: _reflectionBusy,
                onChoose: _openCharacterSetup,
                onProgress: _openMentiProgress,
                onCheckIn: _saveDailyReflection,
                primaryCheckIn: !adult,
              ) else if (_progressLoading)
                const Center(child: CircularProgressIndicator())
              else Card(child: Padding(padding: const EdgeInsets.all(18),
                child: Column(children: [
                  Text(strings.homeCheckInUnavailable),
                  TextButton(onPressed: _loadReflections,
                    child: Text(strings.homeRetryProgress)),
                ]))),
              if (MentiAnimationScope.of(context)?.home != null) ...[
                if (!showMaiMenti) const MentiHomeReviewFeedback(),
                OutlinedButton.icon(key: const ValueKey('home-fitness'),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MentiFitnessClub(allowTestMode: true))),
                  icon: const Icon(Icons.fitness_center), label: Text(strings.fitnessTitle)),
              ],
              const SizedBox(height: 12),
              if (adult && _journalReady && _journalSnapshot != null) ...[
                MentiStatusBadge(label: strings.visualTodayEntries(today.length), icon: Icons.calendar_today_outlined),
                const SizedBox(height: 12),
              ],
              HomeAdventureSummary(refreshToken: _dailyRevision, onOpen: _openAdventures),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const ValueKey('open-personal-hub'),
                onPressed: _openPersonalHub,
                icon: const Icon(Icons.dashboard_outlined),
                label: Text(strings.hubTitle)),
              const SizedBox(height: 12),

              if (widget.offerIntro && experience != null && experience.ready && !experience.introSeen)
                MentiPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(strings.experienceIntroInvite),
                  TextButton(key: const ValueKey('open-intro-invite'),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const MentiIntroPage())),
                    child: Text(strings.experienceIntroOpen)),
                ])),
              const SizedBox(height: 12),
              if (!showMaiMenti) DailyMentiMiniCard(
                key: const ValueKey('daily-menti-mini-card'), refreshToken: _dailyRevision,
                onOpenDaily: _saveDailyReflection, onOpenHub: _openPersonalHub),
              if (adult) ...[
              if (_journalReady && _journalSnapshot != null) HomeAdaptiveGrid(children: [
                HomeStatTile(label: strings.homeTodayDrinks, value: '${today.length}',
                  icon: Icons.local_bar_outlined),
                HomeStatTile(label: strings.homeTodaySpending,
                  value: localeCurrency(todayCost, locale), icon: Icons.payments_outlined),
                HomeStatTile(label: strings.homeMonthSpending,
                  value: localeCurrency(monthlyCost, locale), icon: Icons.account_balance_wallet_outlined),
                HomeStatTile(label: strings.homeWeekDays, value: '$loggedWeekDays / 7',
                  icon: Icons.calendar_today_outlined),
              ]) else if (isLoading)
                Semantics(label: strings.homeLoading,
                  child: const Center(child: CircularProgressIndicator()))
              else if (_journalReady) MentiStatusMessage(key: const ValueKey('home-journal-missing'), message: strings.hubMissing,
                onRetry: _canWriteJournal ? _openDrinkPicker : null, retryLabel: strings.experienceAddEntry)
              else Text(strings.homeJournalUnavailable),
              if (_journalReady && _journalSnapshot != null && (todayUnknown > 0 || monthlyUnknown > 0))
                Padding(padding: const EdgeInsets.only(top: 8),
                  child: Text(strings.homeMissingPrices(todayUnknown, monthlyUnknown))),
              const SizedBox(height: 12),
              if (_journalError != null) ...[
                Semantics(liveRegion: true, child: Text(
                  _journalError == 'external' ? strings.entryStale : _journalError == 'load' ? strings.homeJournalLoadError : strings.homeJournalSaveError,
                  key: const ValueKey('journal-error'))),
                TextButton(onPressed: _journalSaving || isLoading ? null : loadDrinks, child: Text(strings.homeJournalRetry)),
              ],
              ],
              const SizedBox(height: 23),
              Text(appStrings(context).explore, style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Card(child:ExpansionTile(key:const ValueKey('home-more-features'),
                initiallyExpanded:_moreExpanded,onExpansionChanged:(value)=>_moreExpanded=value,
                title:Text(strings.homeMore),leading:const Icon(Icons.apps_rounded),
                childrenPadding:const EdgeInsets.all(12),children:[
              if (adult) OutlinedButton.icon(onPressed: _journalReady ? _openFinanceCenter : null,
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: Text(appStrings(context).financeCenter)),
              const SizedBox(height: 10),
              HomeAdaptiveGrid(children: [
                HomeActionCard(title: strings.wellbeing, subtitle: adult ? strings.wellbeingHint : strings.wellbeingSafeHint,
                  icon: Icons.favorite_border_rounded, onTap: _openWellbeingJournal),
                if (adult) HomeActionCard(title: strings.savings, subtitle: strings.savingsHint,
                  icon: Icons.savings_outlined, onTap: _journalReady ? _openSavingsGoals : null),
                if (adult) HomeActionCard(title: strings.weeklyInsights, subtitle: strings.weeklyInsightsHint,
                  icon: Icons.insights_outlined, onTap: _journalReady ? _openLifestyleInsights : null),
                HomeActionCard(title: strings.challengeTitle,subtitle:strings.challengeOptional,
                  icon:Icons.emoji_events_outlined,onTap:()=>Navigator.of(context).push(
                    MaterialPageRoute<void>(builder:(_)=>const WeeklyChallengesPage()))),
                HomeActionCard(title: strings.mentiProgress, subtitle: strings.mentiProgressHint,
                  icon: Icons.auto_awesome_outlined, onTap: _openMentiProgress),
                if (adult) HomeActionCard(title: strings.goals, subtitle: strings.goalsHint,
                  icon: Icons.flag_outlined, onTap: _journalReady ? _openDashboard : null),
                if (adult) HomeActionCard(title: strings.statisticsNav, subtitle: strings.statisticsHint,
                  icon: Icons.bar_chart_rounded, onTap: _journalReady ? _openStatistics : null),
              ]),
              const SizedBox(height: 14),
              if (adult) SizedBox(width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: !_journalReady ? null : _openPersonalGoals,
                  icon: const Icon(Icons.track_changes_rounded),
                  label: Text(appStrings(context).personalGoals),
                )),
              const SizedBox(height: 10),
              if (adult) SizedBox(width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: !_journalReady ? null : _openMentiWeekReport,
                  icon: const Icon(Icons.auto_graph_rounded),
                  label: Text(appStrings(context).weeklyReport),
                )),
              ])),
              if (adult) ...[
              const SizedBox(height: 24),
              Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, runSpacing: 4, children: [
                Text(appStrings(context).recentEntries, style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800)),
                TextButton(onPressed: !_journalReady ? null : _openJournal,
                    child: Text(appStrings(context).allEntries)),
              ]),
              const SizedBox(height: 8),
              _panelCard(child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : recent.isEmpty
                      ? MentiStatusMessage(
                          message: !_journalReady ? strings.homeJournalUnavailable
                              : _journalSnapshot == null ? strings.hubMissing : strings.experienceEmptyJournal,
                          isError: !_journalReady,
                          onRetry: _journalReady ? (_canWriteJournal ? _openDrinkPicker : null) : loadDrinks,
                          retryLabel: _journalReady ? strings.experienceAddEntry : strings.homeJournalRetry)
                      : Column(children: recent.take(4)
                          .map(_recentEntry).toList())),
              const SizedBox(height: 18),
              Text(strings.statisticsCaution,
                  style: TextStyle(color: _muted, fontSize: 12)),
              const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      )),
    );
  }

}

/// Menti folyamatosan lebeg és négy másodpercenként pislog.
class _FloatingMentiAnimated extends StatefulWidget {
  const _FloatingMentiAnimated();

  @override
  State<_FloatingMentiAnimated> createState() => __FloatingMentiAnimatedState();
}

class __FloatingMentiAnimatedState extends State<_FloatingMentiAnimated>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _movement;
  Timer? _blinkTimer;
  Timer? _openEyesTimer;
  bool _eyesClosed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _movement = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _blinkTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() => _eyesClosed = true);
      _openEyesTimer?.cancel();
      _openEyesTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _eyesClosed = false);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/menti.png'), context);
    precacheImage(const AssetImage('assets/images/menti_blink.png'), context);
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _openEyesTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _movement,
      child: Image.asset(
        _eyesClosed
            ? 'assets/images/menti_blink.png'
            : 'assets/images/menti.png',
        width: 230,
        height: 230,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      ),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _movement.value),
        child: child,
      ),
    );
  }
}


/// Legacy animation kept API-compatible, with timers disposed when motion stops.
class FloatingMenti extends StatelessWidget {
  const FloatingMenti({super.key});
  @override
  Widget build(BuildContext context) => MentiMotionScope.animateOf(context)
      ? const _FloatingMentiAnimated()
      : Image.asset('assets/images/menti.png', width: 230, height: 230,
          fit: BoxFit.contain);
}

/// 4.3: mennyiség, alkoholfok és ár egy lépésben.
/// Az ár opcionális; a hiányzó ár nem jelent 0 Ft-os vásárlást.
class _DrinkDetailsSheet extends StatefulWidget {
  const _DrinkDetailsSheet({required this.drink});
  final CatalogDrink drink;

  @override
  State<_DrinkDetailsSheet> createState() => _DrinkDetailsSheetState();
}

class _DrinkDetailsSheetState extends State<_DrinkDetailsSheet> {
  late final TextEditingController _ml;
  late final TextEditingController _percent;
  late final TextEditingController _price;
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _ml = TextEditingController(text: widget.drink.ml.toString());
    _percent = TextEditingController(text: widget.drink.percent.toString());
    _price = TextEditingController();
  }

  @override
  void dispose() {
    _ml.dispose();
    _percent.dispose();
    _price.dispose();
    super.dispose();
  }

  double? _number(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${widget.drink.emoji} ${catalogDrinkLabel(widget.drink.name,appStrings(context))}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(appStrings(context).journalDetailsHint,
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _ml,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: appStrings(context).journalMl, prefixIcon: Icon(Icons.local_drink_outlined)),
                  validator: (value) {
                    final n = int.tryParse((value ?? '').trim());
                    return n == null || n <= 0 || n > 10000
                        ? appStrings(context).journalMlError : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _percent,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: appStrings(context).journalPercent, prefixIcon: Icon(Icons.percent)),
                  validator: (value) {
                    final n = _number(value ?? '');
                    return n == null || !n.isFinite || n < 0 || n > 100
                        ? appStrings(context).journalPercentError : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: appStrings(context).journalOptionalPrice,
                    helperText: appStrings(context).journalPriceHint,
                    helperMaxLines: 4,
                    prefixIcon: Icon(Icons.payments_outlined)),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) return null;
                    final n = _number(value!);
                    return n == null || !n.isFinite || n < 0 || n > 10000000
                        ? appStrings(context).journalPriceError : null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(appStrings(context).journalSave),
                    onPressed: () {
                      if (_submitted || !_formKey.currentState!.validate()) return;
                      _submitted = true;
                      final priceText = _price.text.trim();
                      Navigator.of(context).pop(Drink(
                        widget.drink.name,
                        int.parse(_ml.text.trim()),
                        _number(_percent.text)!,
                        priceFt: priceText.isEmpty ? null : _number(priceText),
                      ));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
