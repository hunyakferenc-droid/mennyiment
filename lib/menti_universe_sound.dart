import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import 'app_language.dart';

const universeMuteKey = 'mennyiment_universe_mute_v1';
const universeVolumeKey = 'mennyiment_universe_volume_v1';

class UniverseSoundScope extends StatefulWidget {
  const UniverseSoundScope({super.key, required this.child});
  final Widget child;

  static VoidCallback? chimeOf(BuildContext context) => _of(context)?.chime;

  static _UniverseSoundState? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SoundInherited>()?.state;

  @override
  State<UniverseSoundScope> createState() => _UniverseSoundState();
}

class _UniverseSoundState extends State<UniverseSoundScope>
    with WidgetsBindingObserver {
  bool _muted = true, _ready = false, _writing = false, _failed = false;
  bool _playing = false, _foreground = true;
  double _volume = .45;
  int _revision = 0;
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _muted = prefs.getBool(universeMuteKey) ?? true;
        _volume = (prefs.getDouble(universeVolumeKey) ?? .45).clamp(0.0, 1.0);
        _failed = false;
        _ready = true;
        _revision++;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _revision++;
        });
      }
    }
  }

  Future<void> _write({bool? muted, double? volume}) async {
    if (_writing) return;
    final oldMuted = _muted;
    final oldVolume = _volume;
    setState(() {
      _writing = true;
      if (muted != null) _muted = muted;
      if (volume != null) _volume = volume;
      _revision++;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = muted != null
          ? await prefs.setBool(universeMuteKey, muted)
          : await prefs.setDouble(universeVolumeKey, volume!);
      if (!ok) throw StateError('Sound preference write failed');
      if (mounted) {
        _failed = false;
        if (_muted) {
          await _controller?.pause();
        } else {
          chime();
        }
      }
    } catch (_) {
      if (mounted) {
        _failed = true;
        _muted = oldMuted;
        _volume = oldVolume;
      }
    } finally {
      if (mounted) {
        setState(() {
          _writing = false;
          _revision++;
        });
      }
    }
  }

  void chime() => unawaited(_play());

  Future<void> _play() async {
    if (!_ready || _muted || _volume == 0 || _playing || !_foreground) return;
    _playing = true;
    final player = _controller ??= VideoPlayerController.asset(
      'assets/universe/chime.mp4',
    );
    try {
      if (!player.value.isInitialized) await player.initialize();
      if (!mounted || _muted || !_foreground) return;
      await player.setVolume(_volume);
      await player.seekTo(Duration.zero);
      if (mounted && !_muted && _foreground) await player.play();
    } catch (_) {
      if (identical(_controller, player)) {
        _controller = null;
        unawaited(player.dispose());
      }
    } finally {
      _playing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) unawaited(_controller?.pause());
  }

  @override
  void dispose() {
    _foreground = false;
    WidgetsBinding.instance.removeObserver(this);
    final player = _controller;
    _controller = null;
    unawaited(player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _SoundInherited(state: this, revision: _revision, child: widget.child);
}

class _SoundInherited extends InheritedWidget {
  const _SoundInherited({
    required this.state,
    required this.revision,
    required super.child,
  });
  final _UniverseSoundState state;
  final int revision;

  @override
  bool updateShouldNotify(_SoundInherited oldWidget) =>
      revision != oldWidget.revision;
}

class UniverseSoundPreference extends StatefulWidget {
  const UniverseSoundPreference({super.key});

  @override
  State<UniverseSoundPreference> createState() =>
      _UniverseSoundPreferenceState();
}

class _UniverseSoundPreferenceState extends State<UniverseSoundPreference> {
  double? _dragVolume;

  @override
  Widget build(BuildContext context) {
    final sound = UniverseSoundScope._of(context);
    if (sound == null) return const SizedBox.shrink();
    final s = appStrings(context);
    final hu = s.localeName == 'hu';
    final volume = _dragVolume ?? sound._volume;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: Text(hu ? 'Hangeffektusok' : 'Sound effects'),
          value: !sound._muted,
          onChanged: sound._ready && !sound._writing
              ? (value) => sound._write(muted: !value)
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(hu ? 'Hangerő' : 'Volume'),
        ),
        Slider(
          value: volume,
          divisions: 10,
          label: '${(volume * 100).round()}%',
          onChanged: !sound._ready || sound._writing || sound._muted
              ? null
              : (value) => setState(() => _dragVolume = value),
          onChangeEnd: (value) async {
            await sound._write(volume: value);
            if (mounted) setState(() => _dragVolume = null);
          },
        ),
        if (sound._failed)
          TextButton(onPressed: sound._load, child: Text(s.homeRetryProgress)),
      ],
    );
  }
}
