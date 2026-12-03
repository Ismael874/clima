import 'package:flutter/material.dart' show DateTimeRange;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/observacion.dart';
import '../models/perfil.dart';

/// Filtros aplicables al listado de observaciones.
class FiltroObs {
  final DateTimeRange? rango;
  final String? categoria;
  final String? lugar;
  final bool soloGps;

  const FiltroObs({this.rango, this.categoria, this.lugar, this.soloGps = false});

  bool get activo =>
      rango != null ||
      categoria != null ||
      (lugar != null && lugar!.isNotEmpty) ||
      soloGps;

  static const vacio = FiltroObs();
}

/// Acceso a la base de datos local SQLite (sqflite).
///
/// Todo el almacenamiento es local; la app no usa red para su funcionamiento.
class Db {
  Db._();
  static final Db instance = Db._();

  static const _nombreArchivo = 'cielo_obs.db';
  static const _version = 1;

  Database? _db;

  Future<Database> get _database async => _db ??= await _abrir();

  Future<String> _ruta() async => p.join(await getDatabasesPath(), _nombreArchivo);

  Future<Database> _abrir() async {
    return openDatabase(
      await _ruta(),
      version: _version,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE observacion(
            id                INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo            TEXT NOT NULL,
            fecha_hora        TEXT NOT NULL,
            lat               REAL,
            lng               REAL,
            precision_m       REAL,
            ubicacion_texto   TEXT,
            duracion_seg      INTEGER,
            categoria         TEXT NOT NULL,
            condiciones_cielo TEXT NOT NULL,
            direccion         TEXT,
            altura            TEXT,
            descripcion       TEXT NOT NULL DEFAULT '',
            foto_path         TEXT,
            audio_path        TEXT,
            creado_en         TEXT NOT NULL
          )''');
        await db.execute('CREATE INDEX idx_obs_fecha ON observacion(fecha_hora)');
        await db.execute('CREATE INDEX idx_obs_categoria ON observacion(categoria)');
        await db.execute('''
          CREATE TABLE perfil(
            id         INTEGER PRIMARY KEY CHECK (id = 1),
            nombre     TEXT,
            apellido   TEXT,
            matricula  TEXT,
            foto_path  TEXT,
            frase      TEXT
          )''');
      },
    );
  }

  // ---------------------------------------------------------------- Observaciones

  Future<int> insertar(Observacion o) async =>
      (await _database).insert('observacion', o.toMap()..remove('id'));

  Future<void> actualizar(Observacion o) async {
    await (await _database)
        .update('observacion', o.toMap(), where: 'id = ?', whereArgs: [o.id]);
  }

  Future<void> eliminar(int id) async {
    await (await _database).delete('observacion', where: 'id = ?', whereArgs: [id]);
  }

  Future<Observacion?> obtener(int id) async {
    final rows = await (await _database)
        .query('observacion', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Observacion.fromMap(rows.first);
  }

  Future<List<Observacion>> listar([FiltroObs f = FiltroObs.vacio]) async {
    final where = <String>[];
    final args = <Object?>[];

    if (f.rango != null) {
      final desde = DateTime(f.rango!.start.year, f.rango!.start.month, f.rango!.start.day);
      final hasta = DateTime(f.rango!.end.year, f.rango!.end.month, f.rango!.end.day)
          .add(const Duration(days: 1));
      where.add('fecha_hora >= ? AND fecha_hora < ?');
      args.addAll([desde.toIso8601String(), hasta.toIso8601String()]);
    }
    if (f.categoria != null) {
      where.add('categoria = ?');
      args.add(f.categoria);
    }
    if (f.lugar != null && f.lugar!.trim().isNotEmpty) {
      where.add('ubicacion_texto LIKE ?');
      args.add('%${f.lugar!.trim()}%');
    }
    if (f.soloGps) {
      where.add('lat IS NOT NULL AND lng IS NOT NULL');
    }

    final rows = await (await _database).query(
      'observacion',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'fecha_hora DESC',
    );
    return rows.map(Observacion.fromMap).toList();
  }

  /// Lugares escritos anteriormente (para sugerencias del filtro y el formulario).
  Future<List<String>> lugaresUsados() async {
    final rows = await (await _database).rawQuery(
      'SELECT DISTINCT ubicacion_texto AS l FROM observacion '
      'WHERE ubicacion_texto IS NOT NULL ORDER BY l COLLATE NOCASE',
    );
    return rows.map((r) => r['l'] as String).toList();
  }

  Future<int> contar() async {
    final r = await (await _database).rawQuery('SELECT COUNT(*) AS c FROM observacion');
    return (r.first['c'] as int?) ?? 0;
  }

  /// Todas las rutas de archivos multimedia referenciadas.
  Future<List<String>> rutasMedia() async {
    final rows = await (await _database)
        .query('observacion', columns: ['foto_path', 'audio_path']);
    return [
      for (final r in rows) ...[r['foto_path'], r['audio_path']].whereType<String>(),
    ];
  }

  // ---------------------------------------------------------------- Perfil

  Future<Perfil?> perfil() async {
    final rows = await (await _database).query('perfil', where: 'id = 1', limit: 1);
    return rows.isEmpty ? null : Perfil.fromMap(rows.first);
  }

  Future<void> guardarPerfil(Perfil perfil) async {
    await (await _database).insert('perfil', perfil.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------------------------------------------------------------- Borrado total

  /// Cierra y elimina el archivo de la base de datos completo.
  Future<void> borrarTodo() async {
    await _db?.close();
    _db = null;
    await deleteDatabase(await _ruta());
  }
}
