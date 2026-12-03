import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../data/db.dart';
import '../data/media_store.dart';
import '../models/catalogos.dart';
import '../models/observacion.dart';
import '../services/app_state.dart';
import '../services/location_service.dart';
import '../widgets/voice_note_recorder.dart';

/// Formulario para crear o editar una observación.
/// Pensado para campo: valores por defecto (fecha = ahora, cielo despejado),
/// títulos rápidos y botones grandes.
class ObsFormScreen extends StatefulWidget {
  final Observacion? existente;
  const ObsFormScreen({super.key, this.existente});

  @override
  State<ObsFormScreen> createState() => _ObsFormScreenState();
}

class _ObsFormScreenState extends State<ObsFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Observacion? _orig = widget.existente;

  late final _titulo = TextEditingController(text: _orig?.titulo);
  late final _descripcion = TextEditingController(text: _orig?.descripcion);
  late final _ubicacion = TextEditingController(text: _orig?.ubicacionTexto);
  late final _duracion = TextEditingController();

  late DateTime _fecha = _orig?.fechaHora ?? DateTime.now();
  late String? _categoria = _orig?.categoria;
  late String _condicion = _orig?.condicionesCielo ?? Catalogos.condiciones.first.valor;
  late String? _direccion = _orig?.direccion;
  late String? _altura = _orig?.altura;
  bool _duracionEnMin = false;

  double? _lat, _lng, _precision;
  bool _buscandoGps = false;
  String? _errorGps;

  String? _foto; // ruta actual (puede ser temporal hasta guardar)
  String? _audio; // ruta actual (ya en almacenamiento privado)
  bool _guardando = false;
  bool _guardado = false;
  bool _sucio = false;

  bool get _editando => _orig != null;

  @override
  void initState() {
    super.initState();
    _lat = _orig?.lat;
    _lng = _orig?.lng;
    _precision = _orig?.precisionM;
    _foto = _orig?.fotoPath;
    _audio = _orig?.audioPath;
    final d = _orig?.duracionSeg;
    if (d != null) {
      _duracionEnMin = d >= 60 && d % 60 == 0;
      _duracion.text = (_duracionEnMin ? d ~/ 60 : d).toString();
    }
    for (final c in [_titulo, _descripcion, _ubicacion, _duracion]) {
      c.addListener(_marcarSucio);
    }
    if (!_editando) _gpsSilencioso();
  }

  @override
  void dispose() {
    // Si se descartó el formulario, limpiar la nota de voz que no se guardó.
    if (!_guardado && _audio != null && _audio != _orig?.audioPath) {
      MediaStore.borrar(_audio);
    }
    for (final c in [_titulo, _descripcion, _ubicacion, _duracion]) {
      c.dispose();
    }
    super.dispose();
  }

  void _marcarSucio() => _sucio = true;

  void _set(VoidCallback f) => setState(() {
        f();
        _sucio = true;
      });

  // ------------------------------------------------------------------ GPS

  /// Intenta tomar el GPS al abrir, solo si ya hay permiso (sin molestar).
  Future<void> _gpsSilencioso() async {
    final p = await Geolocator.checkPermission();
    if (p == LocationPermission.always || p == LocationPermission.whileInUse) {
      _capturarGps();
    }
  }

  Future<void> _capturarGps() async {
    setState(() {
      _buscandoGps = true;
      _errorGps = null;
    });
    try {
      final pos = await LocationService.actual();
      if (!mounted) return;
      _set(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _precision = pos.accuracy;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorGps = e.toString());
    } finally {
      if (mounted) setState(() => _buscandoGps = false);
    }
  }

  // ------------------------------------------------------------------ Fecha

  Future<void> _elegirFecha() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_fecha));
    if (!mounted) return;
    _set(() => _fecha = DateTime(d.year, d.month, d.day, t?.hour ?? _fecha.hour,
        t?.minute ?? _fecha.minute));
  }

  // ------------------------------------------------------------------ Foto

  Future<void> _tomarFoto(ImageSource fuente) async {
    try {
      final x = await ImagePicker().pickImage(
        source: fuente,
        maxWidth: 1920,
        imageQuality: 82, // equilibrio calidad / espacio
      );
      if (x != null) _set(() => _foto = x.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo obtener la foto: $e')));
    }
  }

  // ------------------------------------------------------------------ Guardar

  int? _duracionSegundos() {
    final n = int.tryParse(_duracion.text.trim());
    if (n == null || n <= 0) return null;
    return _duracionEnMin ? n * 60 : n;
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    if (_categoria == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Elige una categoría.')));
      return;
    }
    setState(() => _guardando = true);
    try {
      // Foto: copiar al almacenamiento privado si es nueva; borrar la anterior.
      var foto = _foto;
      if (foto != null && foto != _orig?.fotoPath) {
        foto = await MediaStore.importar(foto, prefijo: 'foto');
      }
      if (_orig?.fotoPath != null && _orig!.fotoPath != foto) {
        await MediaStore.borrar(_orig.fotoPath);
      }
      if (_orig?.audioPath != null && _orig!.audioPath != _audio) {
        await MediaStore.borrar(_orig.audioPath);
      }

      final obs = Observacion(
        id: _orig?.id,
        titulo: _titulo.text.trim(),
        fechaHora: _fecha,
        lat: _lat,
        lng: _lng,
        precisionM: _precision,
        ubicacionTexto: _ubicacion.text,
        duracionSeg: _duracionSegundos(),
        categoria: _categoria!,
        condicionesCielo: _condicion,
        direccion: _direccion,
        altura: _altura,
        descripcion: _descripcion.text.trim(),
        fotoPath: foto,
        audioPath: _audio,
        creadoEn: _orig?.creadoEn ?? DateTime.now(),
      );
      if (_editando) {
        await Db.instance.actualizar(obs);
      } else {
        await Db.instance.insertar(obs);
      }
      _guardado = true;
      AppState.notificarCambio();
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_editando ? 'Observación actualizada' : '✨ Observación guardada')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
    }
  }

  Future<bool> _confirmarSalida() async {
    if (!_sucio) return true;
    final r = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Descartar cambios?'),
        content: const Text('La información no guardada se perderá.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Seguir editando')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Descartar')),
        ],
      ),
    );
    return r ?? false;
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmarSalida() && context.mounted) {
          _sucio = false;
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editando ? 'Editar observación' : 'Nueva observación'),
          actions: [
            IconButton(
              tooltip: 'Guardar',
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.check),
            ),
          ],
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _seccionQue(),
              _seccionCuando(),
              _seccionDonde(),
              _seccionCielo(),
              _seccionMultimedia(),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_editando ? 'Guardar cambios' : 'Guardar observación'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _seccionQue() => _Seccion(
        icono: Icons.auto_awesome,
        titulo: '¿Qué viste?',
        children: [
          TextFormField(
            controller: _titulo,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
                labelText: 'Título *', hintText: 'Ej.: Halo solar, Nube lenticular'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe un título' : null,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final (t, c) in Catalogos.presets)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(t),
                      onPressed: () => _set(() {
                        _titulo.text = t;
                        _categoria = c;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('Categoría *'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in Catalogos.categorias)
                ChoiceChip(
                  avatar: Icon(c.icono, size: 18, color: c.color),
                  label: Text(c.valor),
                  selected: _categoria == c.valor,
                  onSelected: (_) => _set(() => _categoria = c.valor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descripcion,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Descripción detallada',
              hintText: 'Qué se vio, forma, color, movimiento…',
              alignLabelWithHint: true,
            ),
          ),
        ],
      );

  Widget _seccionCuando() => _Seccion(
        icono: Icons.schedule,
        titulo: '¿Cuándo?',
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(DateFormat("EEEE d 'de' MMMM yyyy").format(_fecha)),
            subtitle: Text(DateFormat('h:mm a').format(_fecha)),
            trailing: TextButton(onPressed: _elegirFecha, child: const Text('Cambiar')),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _duracion,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                      labelText: 'Duración estimada', prefixIcon: Icon(Icons.timer_outlined)),
                ),
              ),
              const SizedBox(width: 8),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('seg')),
                  ButtonSegment(value: true, label: Text('min')),
                ],
                selected: {_duracionEnMin},
                onSelectionChanged: (s) => _set(() => _duracionEnMin = s.first),
              ),
            ],
          ),
        ],
      );

  Widget _seccionDonde() {
    final cs = Theme.of(context).colorScheme;
    return _Seccion(
      icono: Icons.place,
      titulo: '¿Dónde?',
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(_lat != null ? Icons.gps_fixed : Icons.gps_not_fixed,
                  color: _lat != null ? Colors.greenAccent.shade400 : cs.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: _buscandoGps
                    ? const Text('Buscando señal GPS…')
                    : _lat != null
                        ? Text(
                            '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'
                            '${_precision != null ? '\n±${_precision!.round()} m' : ''}')
                        : Text(_errorGps ?? 'GPS opcional (no necesita internet)',
                            style: TextStyle(
                                color: _errorGps != null ? cs.error : cs.onSurfaceVariant)),
              ),
              if (_buscandoGps)
                const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              else ...[
                if (_lat != null)
                  IconButton(
                    tooltip: 'Quitar coordenadas',
                    onPressed: () => _set(() => _lat = _lng = _precision = null),
                    icon: const Icon(Icons.close),
                  ),
                IconButton.filledTonal(
                  tooltip: 'Capturar GPS',
                  onPressed: _capturarGps,
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _ubicacion,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Ubicación (texto)',
            hintText: 'Sector, municipio, provincia',
            prefixIcon: Icon(Icons.edit_location_alt_outlined),
          ),
        ),
      ],
    );
  }

  Widget _seccionCielo() => _Seccion(
        icono: Icons.wb_twilight,
        titulo: 'Cielo y posición',
        children: [
          const Text('Condiciones del cielo'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in Catalogos.condiciones)
                ChoiceChip(
                  avatar: Icon(c.icono, size: 18, color: c.color),
                  label: Text(c.valor),
                  selected: _condicion == c.valor,
                  onSelected: (_) => _set(() => _condicion = c.valor),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Dirección en el cielo'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final d in Catalogos.direcciones)
                ChoiceChip(
                  label: Text(d),
                  selected: _direccion == d,
                  onSelected: (s) => _set(() => _direccion = s ? d : null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Altura estimada'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final a in Catalogos.alturas)
                ChoiceChip(
                  label: Text(a),
                  selected: _altura == a,
                  onSelected: (s) => _set(() => _altura = s ? a : null),
                ),
            ],
          ),
        ],
      );

  Widget _seccionMultimedia() => _Seccion(
        icono: Icons.perm_media_outlined,
        titulo: 'Foto y nota de voz (opcional)',
        children: [
          if (_foto != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(File(_foto!), height: 200, width: double.infinity, fit: BoxFit.cover,
                  cacheWidth: 1080),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _set(() => _foto = null),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Quitar foto'),
              ),
            ),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _tomarFoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Cámara'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _tomarFoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          VoiceNoteRecorder(
            path: _audio,
            onChanged: (nueva) {
              // Borrar grabaciones intermedias no guardadas.
              if (_audio != null && _audio != _orig?.audioPath && _audio != nueva) {
                MediaStore.borrar(_audio);
              }
              _set(() => _audio = nueva);
            },
          ),
        ],
      );
}

class _Seccion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final List<Widget> children;
  const _Seccion({required this.icono, required this.titulo, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Icon(icono, color: cs.secondary, size: 20),
                const SizedBox(width: 8),
                Text(titulo,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
