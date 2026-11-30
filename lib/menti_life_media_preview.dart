import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'app_language.dart';
import 'menti_life_complete.dart' show RoomDecor;
import 'menti_local_still.dart';
import 'menti_universe.dart' show UniversePage;

const lifeMediaReview = bool.fromEnvironment('MENTI_ALIVE_REVIEW');

class LifeMediaPreview {
  static final images = ValueNotifier<Map<String, Uint8List>>(const {});
  static const scenes = [
    'home',
    'forest',
    'observatory',
    'arcade',
    'map',
    'star-run',
  ];

  static void store(String slot, Uint8List? bytes) {
    if (!lifeMediaReview) return;
    final next = Map<String, Uint8List>.of(images.value);
    if (bytes == null) {
      next.remove(slot);
    } else {
      next[slot] = bytes;
    }
    if (next.values.fold<int>(0, (total, bytes) => total + bytes.length) >
        16000000) {
      throw const FormatException('Preview memory budget exceeded');
    }
    images.value = Map.unmodifiable(next);
  }
}

class LifeMediaImage extends StatelessWidget {
  const LifeMediaImage(
    this.slot, {
    super.key,
    required this.asset,
    this.alignment = Alignment.center,
    this.fit = BoxFit.cover,
    this.height,
  });
  final String slot, asset;
  final Alignment alignment;
  final BoxFit fit;
  final double? height;

  @override
  Widget build(BuildContext context) {
    Widget render(Uint8List? bytes) => bytes == null
        ? Image.asset(
            asset,
            alignment: alignment,
            fit: fit,
            height: height,
            excludeFromSemantics: true,
          )
        : Image.memory(
            bytes,
            alignment: alignment,
            fit: fit,
            height: height,
            excludeFromSemantics: true,
            gaplessPlayback: true,
          );
    if (!lifeMediaReview) return render(null);
    return ValueListenableBuilder(
      valueListenable: LifeMediaPreview.images,
      builder: (_, images, _) => render(images[slot]),
    );
  }
}

class LifeMediaPreviewPage extends StatefulWidget {
  const LifeMediaPreviewPage({super.key});

  @override
  State<LifeMediaPreviewPage> createState() => _LifeMediaPreviewPageState();
}

class _LifeMediaPreviewPageState extends State<LifeMediaPreviewPage> {
  String _slot = 'home';
  bool _busy = false, _failed = false;

  Future<void> _pick() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final slot = _slot;
    try {
      final bytes = await pickLocalStill(
        edge: slot.startsWith('decor:') ? 450 : 1300,
        resultLimit: 6800000,
      );
      if (mounted && bytes != null) LifeMediaPreview.store(slot, bytes);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hu = appStrings(context).localeName == 'hu';
    final slots = {
      'home': hu ? 'Otthon' : 'Home',
      'forest': hu ? 'Kalanderdő' : 'Adventure Woods',
      'observatory': hu ? 'Csillagpark' : 'Starlight Park',
      'arcade': hu ? 'Játékterem' : 'Arcade',
      'map': hu ? 'Világtérkép' : 'World map',
      'star-run': hu ? 'Csillagfutam' : 'Star Run',
      for (final item in RoomDecor.values)
        'decor:${item.asset}': item.label(hu),
    };
    final decoration = _slot.startsWith('decor:');
    final asset = decoration
        ? 'assets/life_complete/decor/${_slot.substring(6)}.webp'
        : _slot == 'star-run'
        ? 'assets/life_complete/star-run.webp'
        : 'assets/life/$_slot.webp';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          hu ? 'Környezeti média előnézete' : 'Environment media preview',
        ),
      ),
      body: UniversePage(
        children: [
          Text(
            hu
                ? 'A helyi kép az aktuális munkamenetben, a hozzá tartozó helyszínen is kipróbálható.'
                : 'Try a local image in its scene for the duration of this session.',
          ),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: hu ? 'Helyszín vagy tárgy' : 'Scene or object',
            ),
            initialValue: _slot,
            isExpanded: true,
            onChanged: _busy
                ? null
                : (slot) => setState(() {
                    _slot = slot ?? _slot;
                    _failed = false;
                  }),
            items: [
              for (final entry in slots.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 275,
              child: LifeMediaImage(
                _slot,
                asset: asset,
                fit: decoration ? BoxFit.contain : BoxFit.cover,
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: LifeMediaPreview.images,
            builder: (_, images, _) => Text(
              images.containsKey(_slot)
                  ? (hu ? 'Helyi próbakép' : 'Local preview')
                  : (hu ? 'Beépített kép' : 'Bundled image'),
            ),
          ),
          FilledButton.icon(
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.file_open_outlined),
            label: Text(hu ? 'Helyi kép kiválasztása' : 'Choose local image'),
          ),
          TextButton(
            onPressed: _busy ? null : () => LifeMediaPreview.store(_slot, null),
            child: Text(
              hu ? 'Beépített kép visszaállítása' : 'Restore bundled image',
            ),
          ),
          if (_failed)
            Text(
              hu
                  ? 'A kép nem olvasható vagy túl nagy.'
                  : 'The image could not be read or is too large.',
            ),
        ],
      ),
    );
  }
}
