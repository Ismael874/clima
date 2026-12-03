import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

String formatoDuracion(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Reproductor compacto de una nota de voz guardada localmente.
class VoiceNotePlayer extends StatefulWidget {
  final String path;
  const VoiceNotePlayer({super.key, required this.path});

  @override
  State<VoiceNotePlayer> createState() => _VoiceNotePlayerState();
}

class _VoiceNotePlayerState extends State<VoiceNotePlayer> {
  final _player = AudioPlayer();
  final _subs = <StreamSubscription>[];
  PlayerState _estado = PlayerState.stopped;
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;
  bool _existe = true;

  @override
  void initState() {
    super.initState();
    _existe = File(widget.path).existsSync();
    if (!_existe) return;
    _subs
      ..add(_player.onPlayerStateChanged.listen((s) => setState(() => _estado = s)))
      ..add(_player.onPositionChanged.listen((p) => setState(() => _pos = p)))
      ..add(_player.onDurationChanged.listen((d) => setState(() => _dur = d)))
      ..add(_player.onPlayerComplete.listen((_) => setState(() => _pos = Duration.zero)));
    _player.setSourceDeviceFile(widget.path);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_estado == PlayerState.playing) {
      await _player.pause();
    } else {
      await _player.play(DeviceFileSource(widget.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (!_existe) {
      return const ListTile(
        leading: Icon(Icons.error_outline),
        title: Text('Archivo de audio no encontrado'),
      );
    }
    final total = _dur.inMilliseconds == 0 ? 1.0 : _dur.inMilliseconds.toDouble();
    return Row(
      children: [
        IconButton.filled(
          iconSize: 30,
          onPressed: _toggle,
          icon: Icon(_estado == PlayerState.playing ? Icons.pause : Icons.play_arrow),
          tooltip: _estado == PlayerState.playing ? 'Pausar' : 'Reproducir',
        ),
        Expanded(
          child: Slider(
            value: _pos.inMilliseconds.clamp(0, total).toDouble(),
            max: total,
            activeColor: cs.secondary,
            onChanged: (v) => _player.seek(Duration(milliseconds: v.round())),
          ),
        ),
        Text('${formatoDuracion(_pos)} / ${formatoDuracion(_dur)}',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(width: 8),
      ],
    );
  }
}
