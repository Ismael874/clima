/// Una observación del cielo registrada en campo.
class Observacion {
  final int? id;
  final String titulo;
  final DateTime fechaHora;
  final double? lat;
  final double? lng;
  final double? precisionM;
  final String? ubicacionTexto;
  final int? duracionSeg;
  final String categoria;
  final String condicionesCielo;
  final String? direccion;
  final String? altura;
  final String descripcion;
  final String? fotoPath;
  final String? audioPath;
  final DateTime creadoEn;

  const Observacion({
    this.id,
    required this.titulo,
    required this.fechaHora,
    this.lat,
    this.lng,
    this.precisionM,
    this.ubicacionTexto,
    this.duracionSeg,
    required this.categoria,
    required this.condicionesCielo,
    this.direccion,
    this.altura,
    this.descripcion = '',
    this.fotoPath,
    this.audioPath,
    required this.creadoEn,
  });

  bool get tieneGps => lat != null && lng != null;

  bool get tieneUbicacion =>
      tieneGps || (ubicacionTexto != null && ubicacionTexto!.trim().isNotEmpty);

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'titulo': titulo,
        'fecha_hora': fechaHora.toIso8601String(),
        'lat': lat,
        'lng': lng,
        'precision_m': precisionM,
        'ubicacion_texto': _blankToNull(ubicacionTexto),
        'duracion_seg': duracionSeg,
        'categoria': categoria,
        'condiciones_cielo': condicionesCielo,
        'direccion': direccion,
        'altura': altura,
        'descripcion': descripcion,
        'foto_path': fotoPath,
        'audio_path': audioPath,
        'creado_en': creadoEn.toIso8601String(),
      };

  factory Observacion.fromMap(Map<String, Object?> m) => Observacion(
        id: m['id'] as int?,
        titulo: m['titulo'] as String,
        fechaHora: DateTime.parse(m['fecha_hora'] as String),
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
        precisionM: (m['precision_m'] as num?)?.toDouble(),
        ubicacionTexto: m['ubicacion_texto'] as String?,
        duracionSeg: m['duracion_seg'] as int?,
        categoria: m['categoria'] as String,
        condicionesCielo: m['condiciones_cielo'] as String,
        direccion: m['direccion'] as String?,
        altura: m['altura'] as String?,
        descripcion: (m['descripcion'] as String?) ?? '',
        fotoPath: m['foto_path'] as String?,
        audioPath: m['audio_path'] as String?,
        creadoEn: DateTime.parse(m['creado_en'] as String),
      );

  /// Versión exportable (para compartir). No incluye rutas internas.
  Map<String, Object?> toExportJson() => {
        'titulo': titulo,
        'fecha_hora': fechaHora.toIso8601String(),
        'ubicacion': {
          'lat': lat,
          'lng': lng,
          'precision_m': precisionM,
          'texto': ubicacionTexto,
        },
        'duracion_seg': duracionSeg,
        'categoria': categoria,
        'condiciones_cielo': condicionesCielo,
        'direccion': direccion,
        'altura': altura,
        'descripcion': descripcion,
        'tiene_foto': fotoPath != null,
        'tiene_audio': audioPath != null,
      };

  static String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}
