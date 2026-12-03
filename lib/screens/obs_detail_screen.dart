import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/db.dart';
import '../data/media_store.dart';
import '../models/catalogos.dart';
import '../models/observacion.dart';
import '../services/app_state.dart';
import '../services/export_service.dart';
import '../widgets/obs_map.dart';
import '../widgets/sky_background.dart';
import '../widgets/voice_note_player.dart';
import 'obs_form_screen.dart';

class ObsDetailScreen extends StatefulWidget {
  final int id;
  const ObsDetailScreen({super.key, required this.id});

  @override
  State<ObsDetailScreen> createState() => _ObsDetailScreenState();
}

class _ObsDetailScreenState extends State<ObsDetailScreen> {
  Observacion? _obs;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final o = await Db.instance.obtener(widget.id);
    if (!mounted) return;
    setState(() {
      _obs = o;
      _cargando = false;
    });
  }

  Future<void> _editar() async {
    final ok = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => ObsFormScreen(existente: _obs)));
    if (ok == true) _cargar();
  }

  Future<void> _eliminar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar observación'),
        content: Text('¿Eliminar “${_obs!.titulo}” y sus archivos? No se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    await MediaStore.borrar(_obs!.fotoPath);
    await MediaStore.borrar(_obs!.audioPath);
    await Db.instance.eliminar(_obs!.id!);
    AppState.notificarCambio();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _compartir() async {
    try {
      await ExportService.compartir(_obs!);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo compartir: $e')));
    }
  }

  void _verFoto() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
          body: Center(
            child: InteractiveViewer(
              maxScale: 5,
              child: Image.file(File(_obs!.fotoPath!)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final o = _obs;
    if (o == null) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('La observación ya no existe.')));
    }

    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cat = Catalogos.categoria(o.categoria);
    final cond = Catalogos.condicion(o.condicionesCielo);
    final tieneFoto = o.fotoPath != null && File(o.fotoPath!).existsSync();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: tieneFoto ? 300 : 170,
            foregroundColor: Colors.white,
            backgroundColor: cs.surfaceContainerHigh,
            actions: [
              IconButton(tooltip: 'Compartir', onPressed: _compartir, icon: const Icon(Icons.share)),
              IconButton(tooltip: 'Editar', onPressed: _editar, icon: const Icon(Icons.edit)),
              IconButton(
                  tooltip: 'Eliminar', onPressed: _eliminar, icon: const Icon(Icons.delete_outline)),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(o.titulo,
                  style: const TextStyle(
                      color: Colors.white, shadows: [Shadow(blurRadius: 6)])),
              background: tieneFoto
                  ? GestureDetector(
                      onTap: _verFoto,
                      child: Stack(fit: StackFit.expand, children: [
                        Image.file(File(o.fotoPath!), fit: BoxFit.cover, cacheWidth: 1200),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.black38, Colors.transparent, Colors.black54],
                            ),
                          ),
                        ),
                      ]),
                    )
                  : SkyBackground(
                      child: Center(child: Icon(cat.icono, size: 64, color: cat.color)),
                    ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              Wrap(spacing: 6, runSpacing: 6, children: [
                Chip(avatar: Icon(cat.icono, color: cat.color, size: 18), label: Text(cat.valor)),
                Chip(avatar: Icon(cond.icono, color: cond.color, size: 18), label: Text(cond.valor)),
              ]),
              const SizedBox(height: 12),
              _Dato(Icons.event, 'Fecha y hora',
                  DateFormat("EEEE d 'de' MMMM yyyy, h:mm a").format(o.fechaHora)),
              if (o.duracionSeg != null)
                _Dato(Icons.timer_outlined, 'Duración estimada', _duracion(o.duracionSeg!)),
              if (o.direccion != null) _Dato(Icons.explore_outlined, 'Dirección', o.direccion!),
              if (o.altura != null) _Dato(Icons.height, 'Altura estimada', o.altura!),
              if (o.descripcion.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Descripción', style: tt.titleSmall?.copyWith(color: cs.secondary)),
                const SizedBox(height: 4),
                Text(o.descripcion, style: tt.bodyLarge),
              ],
              if (o.audioPath != null) ...[
                const SizedBox(height: 16),
                Text('Nota de voz', style: tt.titleSmall?.copyWith(color: cs.secondary)),
                const SizedBox(height: 4),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: VoiceNotePlayer(path: o.audioPath!),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Ubicación', style: tt.titleSmall?.copyWith(color: cs.secondary)),
              const SizedBox(height: 6),
              if (o.ubicacionTexto != null)
                _Dato(Icons.place_outlined, 'Lugar', o.ubicacionTexto!),
              if (o.tieneGps) ...[
                _Dato(
                    Icons.gps_fixed,
                    'Coordenadas',
                    '${o.lat!.toStringAsFixed(5)}, ${o.lng!.toStringAsFixed(5)}'
                        '${o.precisionM != null ? '  (±${o.precisionM!.round()} m)' : ''}'),
                const SizedBox(height: 8),
                ObsMap(lat: o.lat!, lng: o.lng!),
              ],
              if (!o.tieneUbicacion)
                const _Dato(Icons.location_off_outlined, 'Lugar', 'Sin ubicación registrada'),
              const SizedBox(height: 16),
              Text('Registrado: ${DateFormat('d/M/yyyy h:mm a').format(o.creadoEn)}',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            ]),
          ),
        ],
      ),
    );
  }

  static String _duracion(int s) {
    if (s < 60) return '$s segundos';
    final m = s ~/ 60, r = s % 60;
    return r == 0 ? '$m min' : '$m min $r s';
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  const _Dato(this.icono, this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiqueta,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: cs.onSurfaceVariant)),
                Text(valor, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
