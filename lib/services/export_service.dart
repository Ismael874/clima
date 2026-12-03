import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/observacion.dart';

/// Opcional: compartir una observación como JSON (+ foto) usando las apps
/// del teléfono. No es necesario para el funcionamiento offline.
class ExportService {
  ExportService._();

  static Future<void> compartir(Observacion o) async {
    final tmp = await getTemporaryDirectory();
    final json = File(p.join(tmp.path, 'observacion_${o.id ?? 0}.json'));
    await json.writeAsString(
        const JsonEncoder.withIndent('  ').convert(o.toExportJson()));

    final archivos = <XFile>[XFile(json.path, mimeType: 'application/json')];
    if (o.fotoPath != null && await File(o.fotoPath!).exists()) {
      archivos.add(XFile(o.fotoPath!));
    }
    await SharePlus.instance.share(ShareParams(
      subject: 'Observación del cielo: ${o.titulo}',
      text: '🌌 ${o.titulo} — ${o.categoria}\n${o.descripcion}',
      files: archivos,
    ));
  }
}
