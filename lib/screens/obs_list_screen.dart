import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/db.dart';
import '../models/catalogos.dart';
import '../models/observacion.dart';
import '../services/app_state.dart';
import '../widgets/obs_card.dart';
import '../widgets/sky_background.dart';
import '../widgets/wipe_dialog.dart';
import 'obs_detail_screen.dart';
import 'obs_form_screen.dart';

class ObsListScreen extends StatefulWidget {
  const ObsListScreen({super.key});

  @override
  State<ObsListScreen> createState() => _ObsListScreenState();
}

class _ObsListScreenState extends State<ObsListScreen> {
  FiltroObs _filtro = FiltroObs.vacio;
  List<Observacion> _items = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    AppState.datosVersion.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    AppState.datosVersion.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final items = await Db.instance.listar(_filtro);
    if (!mounted) return;
    setState(() {
      _items = items;
      _cargando = false;
    });
  }

  Future<void> _nueva() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ObsFormScreen()));
  }

  Future<void> _abrir(Observacion o) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => ObsDetailScreen(id: o.id!)));
  }

  Future<void> _abrirFiltros() async {
    final lugares = await Db.instance.lugaresUsados();
    if (!mounted) return;
    final nuevo = await showModalBottomSheet<FiltroObs>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FiltrosSheet(inicial: _filtro, lugares: lugares),
    );
    if (nuevo != null) {
      _filtro = nuevo;
      _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.nightlight_round),
            SizedBox(width: 8),
            Text('Cielo Obs'),
          ],
        ),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: AppState.temaOscuro,
            builder: (_, oscuro, _) => IconButton(
              tooltip: oscuro ? 'Modo día' : 'Modo noche',
              icon: Icon(oscuro ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined),
              onPressed: () => AppState.temaOscuro.value = !oscuro,
            ),
          ),
          IconButton(
            tooltip: 'Filtros',
            onPressed: _abrirFiltros,
            icon: Badge(
              isLabelVisible: _filtro.activo,
              child: const Icon(Icons.tune),
            ),
          ),
          IconButton(
            tooltip: 'Borrar todo',
            icon: Icon(Icons.delete_forever, color: cs.error),
            onPressed: () => mostrarBorrarTodo(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nueva,
        icon: const Icon(Icons.add),
        label: const Text('Nueva observación'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                children: [
                  _Resumen(total: _items.length, filtrado: _filtro.activo),
                  if (_filtro.activo) ...[
                    const SizedBox(height: 8),
                    _ChipsFiltro(
                      filtro: _filtro,
                      onLimpiar: () {
                        _filtro = FiltroObs.vacio;
                        _cargar();
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (_items.isEmpty)
                    _Vacio(filtrado: _filtro.activo)
                  else
                    for (final o in _items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ObsCard(obs: o, onTap: () => _abrir(o)),
                      ),
                ],
              ),
            ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final int total;
  final bool filtrado;
  const _Resumen({required this.total, required this.filtrado});

  @override
  Widget build(BuildContext context) {
    final hora = DateTime.now().hour;
    final saludo = hora < 6 || hora >= 19
        ? '🌙 Buenas noches, observador'
        : hora < 12
            ? '☀️ Buenos días, observador'
            : '🌤️ Buenas tardes, observador';
    return SkyBackground(
      radius: 18,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(saludo,
                      style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    '$total ${total == 1 ? 'observación' : 'observaciones'}'
                    '${filtrado ? ' (filtradas)' : ''}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Row(children: [
                    Icon(Icons.offline_pin, size: 14, color: Colors.white70),
                    SizedBox(width: 4),
                    Text('Guardado solo en este dispositivo',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ],
              ),
            ),
            const Icon(Icons.travel_explore, color: Colors.white, size: 44),
          ],
        ),
      ),
    );
  }
}

class _ChipsFiltro extends StatelessWidget {
  final FiltroObs filtro;
  final VoidCallback onLimpiar;
  const _ChipsFiltro({required this.filtro, required this.onLimpiar});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM');
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (filtro.rango != null)
          Chip(
              avatar: const Icon(Icons.date_range, size: 16),
              label: Text(
                  '${df.format(filtro.rango!.start)} – ${df.format(filtro.rango!.end)}')),
        if (filtro.categoria != null)
          Chip(
              avatar: Icon(Catalogos.categoria(filtro.categoria!).icono, size: 16),
              label: Text(filtro.categoria!)),
        if (filtro.lugar?.isNotEmpty == true)
          Chip(avatar: const Icon(Icons.place, size: 16), label: Text(filtro.lugar!)),
        if (filtro.soloGps)
          const Chip(avatar: Icon(Icons.gps_fixed, size: 16), label: Text('Con GPS')),
        ActionChip(
          avatar: const Icon(Icons.clear, size: 16),
          label: const Text('Limpiar'),
          onPressed: onLimpiar,
        ),
      ],
    );
  }
}

class _Vacio extends StatelessWidget {
  final bool filtrado;
  const _Vacio({required this.filtrado});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(filtrado ? Icons.filter_alt_off : Icons.stars,
              size: 72, color: cs.secondary.withValues(alpha: 0.7)),
          const SizedBox(height: 12),
          Text(
            filtrado
                ? 'Ninguna observación coincide con los filtros.'
                : 'Aún no hay observaciones.\nToca “Nueva observación” para registrar la primera.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _FiltrosSheet extends StatefulWidget {
  final FiltroObs inicial;
  final List<String> lugares;
  const _FiltrosSheet({required this.inicial, required this.lugares});

  @override
  State<_FiltrosSheet> createState() => _FiltrosSheetState();
}

class _FiltrosSheetState extends State<_FiltrosSheet> {
  late DateTimeRange? _rango = widget.inicial.rango;
  late String? _categoria = widget.inicial.categoria;
  late bool _soloGps = widget.inicial.soloGps;
  late final _lugar = TextEditingController(text: widget.inicial.lugar);

  @override
  void dispose() {
    _lugar.dispose();
    super.dispose();
  }

  Future<void> _elegirRango() async {
    final ahora = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(ahora.year + 1),
      initialDateRange: _rango,
    );
    if (r != null) setState(() => _rango = r);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM yyyy');
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filtrar observaciones', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const Text('Fecha'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _elegirRango,
                    icon: const Icon(Icons.date_range),
                    label: Text(_rango == null
                        ? 'Cualquier fecha'
                        : '${df.format(_rango!.start)} – ${df.format(_rango!.end)}'),
                  ),
                ),
                if (_rango != null)
                  IconButton(
                      onPressed: () => setState(() => _rango = null),
                      icon: const Icon(Icons.clear)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Categoría'),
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
                    onSelected: (s) => setState(() => _categoria = s ? c.valor : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Lugar'),
            const SizedBox(height: 6),
            TextField(
              controller: _lugar,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.place_outlined),
                hintText: 'Sector, municipio o provincia',
              ),
            ),
            if (widget.lugares.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (final l in widget.lugares.take(8))
                    ActionChip(
                      label: Text(l),
                      onPressed: () => setState(() => _lugar.text = l),
                    ),
                ],
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _soloGps,
              onChanged: (v) => setState(() => _soloGps = v),
              title: const Text('Solo con coordenadas GPS'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, FiltroObs.vacio),
                    child: const Text('Limpiar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      FiltroObs(
                        rango: _rango,
                        categoria: _categoria,
                        lugar: _lugar.text.trim().isEmpty ? null : _lugar.text.trim(),
                        soloGps: _soloGps,
                      ),
                    ),
                    child: const Text('Aplicar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
