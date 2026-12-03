import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

/// Mapa de la observación.
///
/// * **Sin conexión** (por defecto): esquema vectorial de República Dominicana
///   dibujado en el dispositivo, no necesita internet.
/// * **En línea** (opcional): mapa OpenStreetMap si hay datos/Wi-Fi.
class ObsMap extends StatefulWidget {
  final double lat;
  final double lng;
  const ObsMap({super.key, required this.lat, required this.lng});

  @override
  State<ObsMap> createState() => _ObsMapState();
}

class _ObsMapState extends State<ObsMap> {
  bool _enLinea = false;

  @override
  Widget build(BuildContext context) {
    final punto = LatLng(widget.lat, widget.lng);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, icon: Icon(Icons.offline_pin), label: Text('Sin conexión')),
            ButtonSegment(value: true, icon: Icon(Icons.public), label: Text('En línea')),
          ],
          selected: {_enLinea},
          onSelectionChanged: (s) => setState(() => _enLinea = s.first),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 230,
            child: _enLinea
                ? FlutterMap(
                    options: MapOptions(initialCenter: punto, initialZoom: 13),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.cieloobs.cielo_obs',
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: punto,
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: const Icon(Icons.location_pin, size: 44, color: Colors.redAccent),
                        ),
                      ]),
                      const Align(
                        alignment: Alignment.bottomRight,
                        child: ColoredBox(
                          color: Colors.white70,
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text('© OpenStreetMap', style: TextStyle(fontSize: 10, color: Colors.black)),
                          ),
                        ),
                      ),
                    ],
                  )
                : _MapaRdOffline(lat: widget.lat, lng: widget.lng),
          ),
        ),
        if (_enLinea)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('El mapa en línea requiere internet; sin red se verá vacío.',
                style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }
}

class _MapaRdOffline extends StatelessWidget {
  final double lat;
  final double lng;
  const _MapaRdOffline({required this.lat, required this.lng});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dentro = _RdPainter.contiene(lat, lng);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _RdPainter(
              lat: lat,
              lng: lng,
              tierra: cs.surfaceContainerHighest,
              borde: cs.primary,
              mar: cs.surfaceContainerLow,
              texto: cs.onSurfaceVariant,
              punto: cs.secondary,
            ),
          ),
        ),
        if (!dentro)
          Positioned(
            left: 8,
            bottom: 8,
            child: Chip(label: const Text('Punto fuera de República Dominicana')),
          ),
      ],
    );
  }
}

/// Dibuja un contorno simplificado de República Dominicana y el punto GPS.
class _RdPainter extends CustomPainter {
  final double lat, lng;
  final Color tierra, borde, mar, texto, punto;

  _RdPainter({
    required this.lat,
    required this.lng,
    required this.tierra,
    required this.borde,
    required this.mar,
    required this.texto,
    required this.punto,
  });

  static const _minLng = -72.15, _maxLng = -68.15, _minLat = 17.35, _maxLat = 20.05;

  static bool contiene(double lat, double lng) =>
      lat >= _minLat && lat <= _maxLat && lng >= _minLng && lng <= _maxLng;

  // Contorno aproximado (lng, lat), en sentido horario desde Montecristi.
  static const _contorno = <(double, double)>[
    (-71.75, 19.71), (-71.65, 19.88), (-71.30, 19.88), (-70.95, 19.88),
    (-70.69, 19.80), (-70.40, 19.76), (-70.08, 19.65), (-69.90, 19.64),
    (-69.85, 19.38), (-69.62, 19.33), (-69.20, 19.32), (-69.13, 19.28),
    (-69.33, 19.20), (-69.60, 19.22), (-69.70, 19.15), (-69.38, 19.06),
    (-69.05, 18.98), (-68.75, 18.93), (-68.45, 18.75), (-68.32, 18.61),
    (-68.37, 18.50), (-68.42, 18.42), (-68.60, 18.36), (-68.85, 18.36),
    (-68.97, 18.42), (-69.30, 18.45), (-69.60, 18.45), (-69.90, 18.47),
    (-70.03, 18.41), (-70.17, 18.25), (-70.33, 18.23), (-70.53, 18.20),
    (-70.70, 18.38), (-70.95, 18.28), (-71.08, 18.20), (-71.23, 17.90),
    (-71.42, 17.60), (-71.60, 17.75), (-71.74, 18.03), (-71.78, 18.30),
    (-71.95, 18.55), (-71.70, 18.88), (-71.80, 19.15), (-71.70, 19.32),
    (-71.71, 19.55),
  ];

  static const _ciudades = <(String, double, double)>[
    ('Santo Domingo', -69.93, 18.48),
    ('Santiago', -70.70, 19.45),
    ('Puerto Plata', -70.69, 19.79),
    ('Punta Cana', -68.40, 18.58),
    ('Barahona', -71.10, 18.21),
    ('Samaná', -69.33, 19.21),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = mar);

    // Proyección equirectangular corregida por latitud, centrada.
    final kx = cos(18.7 * pi / 180);
    final spanX = (_maxLng - _minLng) * kx;
    final spanY = _maxLat - _minLat;
    final escala = min(size.width / spanX, size.height / spanY);
    final ox = (size.width - spanX * escala) / 2;
    final oy = (size.height - spanY * escala) / 2;
    Offset proy(double lo, double la) =>
        Offset(ox + (lo - _minLng) * kx * escala, oy + (_maxLat - la) * escala);

    final path = Path()..moveTo(proy(_contorno.first.$1, _contorno.first.$2).dx,
        proy(_contorno.first.$1, _contorno.first.$2).dy);
    for (final c in _contorno.skip(1)) {
      final o = proy(c.$1, c.$2);
      path.lineTo(o.dx, o.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = tierra);
    canvas.drawPath(
        path,
        Paint()
          ..color = borde.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);

    for (final (nombre, lo, la) in _ciudades) {
      final o = proy(lo, la);
      canvas.drawCircle(o, 2, Paint()..color = texto);
      final tp = TextPainter(
        text: TextSpan(text: nombre, style: TextStyle(color: texto, fontSize: 9)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, o.translate(4, -6));
    }

    if (contiene(lat, lng)) {
      final o = proy(lng, lat);
      canvas.drawCircle(o, 14, Paint()..color = punto.withValues(alpha: 0.25));
      canvas.drawCircle(o, 6, Paint()..color = punto);
      canvas.drawCircle(
          o,
          6,
          Paint()
            ..color = Colors.black54
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }

    // Rosa de los vientos mínima (N).
    final n = TextPainter(
      text: TextSpan(
          text: '▲\nN',
          style: TextStyle(color: texto, fontSize: 10, height: 0.9)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    n.paint(canvas, Offset(size.width - n.width - 10, 8));
  }

  @override
  bool shouldRepaint(_RdPainter old) =>
      old.lat != lat || old.lng != lng || old.tierra != tierra;
}
