import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manejo de fotos y notas de voz en el almacenamiento interno privado de la app
/// (no visible para otras apps, se borra al desinstalar).
class MediaStore {
  MediaStore._();

  static Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory(p.join(base.path, 'media'));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static String _stamp() => DateTime.now().millisecondsSinceEpoch.toString();

  /// Copia un archivo (p. ej. de la cámara o galería) al directorio privado.
  static Future<String> importar(String origen, {String prefijo = 'foto'}) async {
    final dir = await _dir();
    final ext = p.extension(origen).isEmpty ? '.jpg' : p.extension(origen);
    final destino = p.join(dir.path, '${prefijo}_${_stamp()}$ext');
    await File(origen).copy(destino);
    return destino;
  }

  /// Ruta nueva para grabar una nota de voz.
  static Future<String> nuevaRutaAudio() async =>
      p.join((await _dir()).path, 'audio_${_stamp()}.m4a');

  static Future<void> borrar(String? ruta) async {
    if (ruta == null) return;
    try {
      final f = File(ruta);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Si el archivo ya no existe o está bloqueado no es crítico.
    }
  }

  /// Elimina TODOS los archivos multimedia y la caché temporal
  /// (donde la cámara/galería deja copias).
  static Future<void> borrarTodo() async {
    final base = await getApplicationDocumentsDirectory();
    final media = Directory(p.join(base.path, 'media'));
    if (await media.exists()) await media.delete(recursive: true);

    final tmp = await getTemporaryDirectory();
    if (await tmp.exists()) {
      await for (final e in tmp.list()) {
        try {
          await e.delete(recursive: true);
        } catch (_) {}
      }
    }
  }
}
