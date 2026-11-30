import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_language.dart';
import '../menti_complete_looks.dart';
import '../menti_motion.dart';
import '../menti_ui.dart';
import '../l10n/generated/app_localizations.dart';
import 'menti_avatar_renderer.dart';
import 'menti_identity_controller.dart';

class MentiStudioPage extends StatefulWidget {
  const MentiStudioPage({super.key, this.controller, this.layered = false});
  final bool layered;
  final MentiIdentityController? controller;
  @override
  State<MentiStudioPage> createState() => _MentiStudioPageState();
}

class _MentiStudioPageState extends State<MentiStudioPage> {
  MentiIdentityController? _controller;
  bool _owned = false;
  bool _completePage = false;
  bool _leave = false;
  int _tab = 0;
  bool _showPreview = true;
  bool _previewOpen = false;
  bool _nameOpen = false;
  bool _backPending = false;
  static const _sections = [
    ['family', 'age', 'style'],
    ['face', 'eyes', 'hair', 'headwear'],
    ['outfit', 'accent'],
    ['glasses', 'neck', 'held', 'detail', 'back'],
    ['background', 'aura', 'reaction'],
    <String>[],
  ];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    _controller = widget.controller ?? MentiIdentityScope.of(context);
    _owned = _controller == null;
    _controller ??= MentiIdentityController();
    if (!_controller!.ready) {
      _controller!.load();
    } else {
      _controller!.refreshXp();
    }
  }

  @override
  void dispose() {
    if (_owned) _controller?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_controller!.saving) return;
    final complete = widget.layered ? CompleteLookScope.of(context) : null;
    var ok = await _controller!.save();
    if (!mounted) return;
    if (ok && complete?.selection.active == true) {
      ok = await complete!.save(complete.selection.copyWith(active: false));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? appStrings(context).avatarSaved
              : appStrings(context).avatarSaveError,
        ),
      ),
    );
  }

  Future<String?> _askName({String? initial}) async {
    if (_nameOpen) return null;
    _nameOpen = true;
    try {
      final input = TextEditingController(text: initial);
      final s = appStrings(context);
      final route = DialogRoute<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(s.avatarPresetName),
          content: TextField(
            key: const ValueKey('preset-name'),
            controller: input,
            maxLength: 80,
            autofocus: true,
            decoration: InputDecoration(labelText: s.avatarPresetName),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.avatarCancel),
            ),
            FilledButton(
              onPressed: () {
                if (input.text.trim().isNotEmpty) {
                  Navigator.pop(ctx, input.text.trim());
                }
              },
              child: Text(s.avatarSave),
            ),
          ],
        ),
      );
      final result = await Navigator.of(context).push(route);
      await route.completed;
      input.dispose();
      return result;
    } finally {
      _nameOpen = false;
    }
  }

  Future<void> _preset() async {
    final name = await _askName();
    if (name == null || !mounted) return;
    if (_controller!.addPreset(name)) await _save();
  }

  Future<void> _rename() async {
    final name = await _askName(initial: _controller!.draft.profile.name);
    if (name != null && mounted) _controller!.rename(name);
  }

  Future<void> _back() async {
    if (_controller!.saving || _backPending || _leave) return;
    _backPending = true;
    try {
      if (_controller!.dirty) {
        final s = appStrings(context);
        final discard = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            scrollable: true,
            title: Text(s.avatarUnsaved),
            content: Text(s.avatarUnsavedBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.avatarCancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(s.avatarDiscard),
              ),
            ],
          ),
        );
        if (discard != true || !mounted) return;
        _controller!.revert();
      }
      if (!mounted) return;
      setState(() => _leave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    } finally {
      _backPending = false;
    }
  }

  String _fieldLabel(AppLocalizations s, String field) => switch (field) {
    'family' => s.avatarFieldFamily,
    'age' => s.avatarFieldAge,
    'style' => s.avatarFieldStyle,
    'face' => s.avatarFieldFace,
    'eyes' => s.avatarFieldEyes,
    'hair' => s.avatarFieldHair,
    'headwear' => s.avatarFieldHeadwear,
    'outfit' => s.avatarFieldOutfit,
    'accent' => s.avatarFieldAccent,
    'glasses' => s.avatarFieldGlasses,
    'neck' => s.avatarFieldNeck,
    'held' => s.avatarFieldHeld,
    'detail' => s.avatarFieldDetail,
    'back' => s.avatarFieldBack,
    'background' => s.avatarFieldBackground,
    'aura' => s.avatarFieldAura,
    _ => s.avatarFieldReaction,
  };
  Widget _choices(String field, AppLocalizations s) {
    final c = _controller!;
    final selected = field == 'reaction'
        ? c.draft.profile.reaction.style
        : c.draft.profile.visual.value(field);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Text(
            _fieldLabel(s, field),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (field == 'hair')
          SwitchListTile(
            key: const ValueKey('studio-hair-visible'),
            title: Text(s.avatarHairVisible),
            subtitle: Text(s.avatarHairOptional),
            value: c.draft.profile.visual.hairVisible,
            onChanged: c.writable ? c.setHairVisible : null,
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          key: ValueKey('choices-$field'),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final o in c.choices(field))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: SizedBox(
                    width: 176,
                    child: Semantics(
                      identifier: 'option-$field-${o.id}',
                      selected: selected == o.id,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        color: selected == o.id
                            ? const Color(0xFF3A274F)
                            : const Color(0xFF241D30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: selected == o.id
                                ? const Color(0xFFB58BE6)
                                : const Color(0xFF493552),
                            width: selected == o.id ? 2 : 1,
                          ),
                        ),
                        child: InkWell(
                          key: ValueKey('option-$field-${o.id}'),
                          onTap: c.writable && c.unlocked(o)
                              ? () => c.choose(o)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF3B2B46),
                                        Color(0xFF19131F),
                                      ],
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: RepaintBoundary(
                                      child: MentiPreviewRenderer(
                                        option: o,
                                        profile: c.draft.profile,
                                        size: 132,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(o.label(s), textAlign: TextAlign.center),
                                const SizedBox(height: 4),
                                Text(
                                  !c.unlocked(o)
                                      ? s.avatarLocked(o.level)
                                      : o.level == 1
                                      ? s.avatarDefault
                                      : c.newlyAcquired(o)
                                      ? s.avatarNew
                                      : s.avatarUnlocked,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                if (widget.layered && o.level > 1)
                                  Text(
                                    o.level >= 5
                                        ? (s.localeName == 'hu'
                                              ? 'Legendás'
                                              : 'Legendary')
                                        : o.level >= 3
                                        ? (s.localeName == 'hu'
                                              ? 'Ritka'
                                              : 'Rare')
                                        : (s.localeName == 'hu'
                                              ? 'Különleges'
                                              : 'Uncommon'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  ),
                                SizedBox(
                                  height: 24,
                                  child: selected == o.id
                                      ? const Icon(
                                          Icons.check_circle,
                                          size: 20,
                                          color: Color(0xFF76E4B8),
                                        )
                                      : !c.unlocked(o)
                                      ? const Icon(Icons.lock_outline, size: 18)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _presets(AppLocalizations s) {
    final c = _controller!;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          FilledButton.tonalIcon(
            key: const ValueKey('add-preset'),
            onPressed: c.writable && c.draft.presets.length < 100
                ? _preset
                : null,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: Text(s.avatarAddPreset),
          ),
          const SizedBox(height: 12),
          if (c.draft.presets.isEmpty) Text(s.avatarNoPresets),
          for (final preset in c.draft.presets)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    MentiAvatarRenderer(
                      profile: preset.profile,
                      size: 96,
                      respectCompleteLook: !widget.layered,
                    ),
                    Text(
                      preset.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: c.writable
                              ? () => c.applyPreset(preset)
                              : null,
                          child: Text(s.avatarApply),
                        ),
                        IconButton(
                          tooltip: s.avatarFavorite,
                          onPressed: c.writable
                              ? () => c.favorite(preset)
                              : null,
                          icon: Icon(
                            preset.favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                        ),
                        IconButton(
                          tooltip: s.avatarDuplicate,
                          onPressed: c.writable && c.draft.presets.length < 100
                              ? () async {
                                  final name = await _askName(
                                    initial: preset.name,
                                  );
                                  if (name != null && mounted) {
                                    c.duplicate(preset, name);
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.copy_outlined),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Text(s.avatarPresetHint),
        ],
      ),
    );
  }

  Widget _editor(AppLocalizations s, {Widget? header}) => ListView(
    key: ValueKey('studio-editor-$_tab'),
    children: [
      ?header,
      if (_tab == 0)
        const Padding(
          padding: EdgeInsets.all(18),
          child: MentiMotionPreference(),
        ),
      if (_tab == 5)
        _presets(s)
      else ...[
        for (final f in _sections[_tab]) _choices(f, s),
      ],
      const SizedBox(height: 24),
    ],
  );
  Future<void> _enlarge() async {
    if (_previewOpen) return;
    _previewOpen = true;
    try {
      final profile = _controller!.draft.profile;
      final s = appStrings(context);
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(
              title: Text(profile.name),
              leading: IconButton(
                tooltip: s.avatarClosePreview,
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close),
              ),
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => InteractiveViewer(
                  minScale: 1,
                  maxScale: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: MentiAvatarRenderer(
                        key: const ValueKey('studio-large-preview'),
                        respectCompleteLook: !widget.layered,
                        profile: profile,
                        reaction: _tab == 4 ? profile.reaction.style : null,
                        size: math.min(
                          box.maxWidth - 32,
                          (box.maxHeight - 32) / 1.25,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } finally {
      _previewOpen = false;
    }
  }

  Widget _preview(AppLocalizations s, double maxWidth, double maxHeight) {
    final c = _controller!;
    final profile = c.draft.profile;
    final avatarSize = math.min(400.0, math.max(220.0, maxWidth - 48));
    return SizedBox(
      height: math.max(100, math.min(maxHeight, avatarSize * 1.25 + 48)),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: MentiAvatarRenderer(
                        key: const ValueKey('studio-live-preview'),
                        respectCompleteLook: !widget.layered,
                        profile: profile,
                        reaction: _tab == 4 ? profile.reaction.style : null,
                        animate: false,
                        size: avatarSize,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 12,
                    child: IconButton(
                      key: const ValueKey('studio-enlarge-preview'),
                      tooltip: s.avatarEnlargePreview,
                      onPressed: _enlarge,
                      icon: const Icon(Icons.zoom_in),
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: c.writable ? _rename : null,
              label: Text(
                profile.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer(AppLocalizations s) {
    final c = _controller!;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final large =
              MediaQuery.textScalerOf(context).scale(16) > 23 &&
              box.maxWidth < 500;
          final width = large ? box.maxWidth : (box.maxWidth - 12) / 2;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (c.dirty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: MentiStatusBadge(
                    label: s.avatarDraft,
                    icon: Icons.edit_outlined,
                    highlight: true,
                  ),
                ),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: width,
                    child: OutlinedButton.icon(
                      key: const ValueKey('studio-revert'),
                      onPressed: c.writable && c.dirty ? c.revert : null,
                      icon: const Icon(Icons.undo),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                      ),
                      label: Text(s.visualUndo),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: FilledButton.icon(
                      key: const ValueKey('studio-save'),
                      onPressed: c.writable ? _save : null,
                      icon: const Icon(Icons.check),
                      label: Text(c.saving ? s.avatarSaving : s.avatarSave),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complete = CompleteLookScope.of(context);
    if (!widget.layered &&
        complete?.ready == true &&
        complete!.selection.active) {
      _completePage = true;
    }
    if (_completePage) {
      return const CompleteLooksPage();
    }

    final c = _controller!;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final s = appStrings(context);
        final tabs = [
          s.avatarTabBasics,
          s.avatarTabFace,
          s.avatarTabOutfit,
          s.avatarTabAccessories,
          s.avatarTabAtmosphere,
          s.avatarTabPresets,
        ];
        return PopScope(
          canPop: _leave || (!c.dirty && !c.saving),
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _back();
          },
          child: Scaffold(
            appBar: AppBar(
              toolbarHeight:
                  56 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 2),
              title: Text(
                widget.layered ? 'Menti Studio' : s.avatarStudio,
                maxLines: 2,
              ),
              actions: [
                if (CompleteLookScope.of(context) != null)
                  IconButton(
                    tooltip: s.completeTitle,
                    icon: const Icon(Icons.collections_outlined),
                    onPressed: c.dirty || c.saving
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const CompleteLooksPage(),
                            ),
                          ),
                  ),
                IconButton(
                  key: const ValueKey('studio-preview-toggle'),
                  tooltip: _showPreview
                      ? s.avatarHidePreview
                      : s.avatarShowPreview,
                  onPressed: () => setState(() => _showPreview = !_showPreview),
                  icon: Icon(
                    _showPreview
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: s.avatarMore,
                  onSelected: (action) {
                    if (action == 'random') c.randomize();
                    if (action == 'reset') c.reset();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'random',
                      enabled: c.writable,
                      key: const ValueKey('studio-random'),
                      child: Text(s.avatarRandom),
                    ),
                    PopupMenuItem(
                      value: 'reset',
                      enabled: c.writable,
                      key: const ValueKey('studio-reset'),
                      child: Text(s.avatarReset),
                    ),
                  ],
                ),
              ],
            ),
            bottomNavigationBar: c.ready
                ? Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: _footer(s),
                  )
                : null,
            body: SafeArea(
              child: !c.ready
                  ? Center(
                      child: c.error == null
                          ? const CircularProgressIndicator()
                          : TextButton(
                              onPressed: c.load,
                              child: Text(s.avatarRetry),
                            ),
                    )
                  : Column(
                      children: [
                        if (c.error != null)
                          MaterialBanner(
                            content: Text(s.avatarReadError),
                            actions: [
                              TextButton(
                                onPressed: c.saving ? null : c.load,
                                child: Text(s.avatarRetry),
                              ),
                            ],
                          ),
                        if (c.xpUnavailable)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(s.avatarXpUnavailable),
                          ),
                        if (MediaQuery.viewInsetsOf(context).bottom == 0)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                for (var i = 0; i < tabs.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: ChoiceChip(
                                      key: ValueKey('studio-tab-$i'),
                                      avatar: Icon(
                                        [
                                          Icons.face_outlined,
                                          Icons.visibility_outlined,
                                          Icons.checkroom_outlined,
                                          Icons.watch_outlined,
                                          Icons.landscape_outlined,
                                          Icons.bookmark_outline,
                                        ][i],
                                        size: 18,
                                      ),
                                      label: Text(tabs[i]),
                                      selected: _tab == i,
                                      onSelected: (_) =>
                                          setState(() => _tab = i),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final wide = constraints.maxWidth >= 900;
                              if (wide) {
                                return Row(
                                  children: [
                                    SizedBox(
                                      width: math.min(
                                        560,
                                        constraints.maxWidth * .48,
                                      ),
                                      child: _showPreview
                                          ? _preview(
                                              s,
                                              math.min(
                                                560,
                                                constraints.maxWidth * .48,
                                              ),
                                              constraints.maxHeight,
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    Expanded(child: _editor(s)),
                                  ],
                                );
                              }
                              if (constraints.maxHeight < 360 ||
                                  MediaQuery.textScalerOf(context).scale(1) >
                                      1.5) {
                                return _editor(
                                  s,
                                  header: _showPreview
                                      ? _preview(s, constraints.maxWidth, 240)
                                      : null,
                                );
                              }
                              return Column(
                                children: [
                                  if (_showPreview)
                                    _preview(
                                      s,
                                      constraints.maxWidth,
                                      math.min(
                                        300,
                                        constraints.maxHeight * .43,
                                      ),
                                    ),
                                  Expanded(child: _editor(s)),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
