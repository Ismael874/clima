import 'dart:async';

import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../config.dart';
import '../data/media_store.dart';
import 'voice_note_player.dart';

/// Graba una nota de voz directamente en el almacenamiento privado de la app.
class VoiceNoteRecorder extends StatefulWidget {
  final String? path;
  final ValueChanged<String?> onChanged;
  const VoiceNoteRecorder({super.key, required this.path, required this.onChanged});

  @override
  State<VoiceNoteRecorder> createState() => _VoiceNoteRecorderState();
}

class _VoiceNoteRecorderState extends State<VoiceNoteRecorder> {
  final _rec = AudioRecorder();
  Timer? _timer;
  Duration _transcurrido = Duration.zero;
  bool _grabando = false;

  @override
  void dispose() {
    _timer?.cancel();
    if (_grabando) _rec.stop();
    _rec.dispose();
    super.dispose();
  }

  Future<void> _iniciar() async {
    if (!await _rec.hasPermission()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Se necesita permiso de micrófono.')));
      return;
    }
    final ruta = await MediaStore.nuevaRutaAudio();
    await _rec.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 64000,
        sampleRate: 22050,
        numChannels: 1,
      ),
      path: ruta,
    );
    _transcurrido = Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _transcurrido += const Duration(seconds: 1));
      if (_transcurrido >= AppConfig.maxAudio) _detener();
    });
    setState(() => _grabando = true);
  }

  Future<void> _detener() async {
    _timer?.cancel();
    final ruta = await _rec.stop();
    if (!mounted) return;
    setState(() => _grabando = false);
    widget.onChanged(ruta);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_grabando) {
      return Row(
        children: [
          Icon(Icons.fiber_manual_record, color: cs.error),
          const SizedBox(width: 8),
          Text('Grabando… ${formatoDuracion(_transcurrido)}',
              style: TextStyle(color: cs.error, fontWeight: FontWeight.w600)),
          const Spacer(),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: cs.error),
            onPressed: _detener,
            icon: const Icon(Icons.stop),
            label: const Text('Detener'),
          ),
        ],
      );
    }

    if (widget.path != null) {
      return Column(
        children: [
          VoiceNotePlayer(key: ValueKey(widget.path), path: widget.path!),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _iniciar,
                icon: const Icon(Icons.mic),
                label: const Text('Regrabar'),
              ),
              TextButton.icon(
                onPressed: () => widget.onChanged(null),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Quitar'),
              ),
            ],
          ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: _iniciar,
      icon: const Icon(Icons.mic),
      label: const Text('Grabar nota de voz'),
    );
  }
}
