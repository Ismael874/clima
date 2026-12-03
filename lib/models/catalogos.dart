import 'package:flutter/material.dart';

/// Opción de catálogo con ícono y color.
class OpcionCatalogo {
  final String valor;
  final IconData icono;
  final Color color;
  const OpcionCatalogo(this.valor, this.icono, this.color);
}

class Catalogos {
  Catalogos._();

  static const categorias = <OpcionCatalogo>[
    OpcionCatalogo('Fenómeno atmosférico', Icons.cloud, Color(0xFF64B5F6)),
    OpcionCatalogo('Astronomía', Icons.nightlight_round, Color(0xFFFFD54F)),
    OpcionCatalogo('Aves', Icons.flutter_dash, Color(0xFF81C784)),
    OpcionCatalogo('Aeronave/Objeto artificial', Icons.satellite_alt, Color(0xFFBA68C8)),
    OpcionCatalogo('Otro', Icons.help_outline, Color(0xFF90A4AE)),
  ];

  static const condiciones = <OpcionCatalogo>[
    OpcionCatalogo('Despejado', Icons.wb_sunny_outlined, Color(0xFFFFB74D)),
    OpcionCatalogo('Parcialmente nublado', Icons.wb_cloudy_outlined, Color(0xFF90CAF9)),
    OpcionCatalogo('Nublado', Icons.cloud_outlined, Color(0xFF90A4AE)),
    OpcionCatalogo('Bruma', Icons.foggy, Color(0xFFB0BEC5)),
    OpcionCatalogo('Lluvia ligera', Icons.grain, Color(0xFF4FC3F7)),
  ];

  static const direcciones = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO', 'Cenit'];

  static const alturas = [
    'Horizonte (0–15°)',
    'Baja (15–45°)',
    'Media (45–70°)',
    'Alta (70–90°)',
  ];

  /// Títulos frecuentes para registrar rápido en campo (con su categoría).
  static const presets = <(String, String)>[
    ('Halo solar', 'Fenómeno atmosférico'),
    ('Halo lunar', 'Fenómeno atmosférico'),
    ('Nube lenticular', 'Fenómeno atmosférico'),
    ('Arcoíris', 'Fenómeno atmosférico'),
    ('Fase lunar', 'Astronomía'),
    ('Lluvia de meteoros', 'Astronomía'),
    ('Alineación planetaria', 'Astronomía'),
    ('Aves migratorias', 'Aves'),
    ('Satélite Starlink', 'Aeronave/Objeto artificial'),
    ('Estela de avión', 'Aeronave/Objeto artificial'),
  ];

  static OpcionCatalogo categoria(String valor) => categorias.firstWhere(
        (c) => c.valor == valor,
        orElse: () => categorias.last,
      );

  static OpcionCatalogo condicion(String valor) => condiciones.firstWhere(
        (c) => c.valor == valor,
        orElse: () => condiciones.first,
      );
}
