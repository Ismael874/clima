import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/media_store.dart';

/// Estado global mínimo: tema y aviso de cambios en los datos.
class AppState {
  AppState._();

  /// Tema noche (por defecto) / día.
  static final temaOscuro = ValueNotifier<bool>(true);

  /// Se incrementa cada vez que cambian los datos, para refrescar pantallas.
  static final datosVersion = ValueNotifier<int>(0);

  static void notificarCambio() => datosVersion.value++;

  /// Función de seguridad: elimina base de datos, fotos, audios y caché.
  static Future<void> borrarTodo() async {
    await Db.instance.borrarTodo();
    await MediaStore.borrarTodo();
    notificarCambio();
  }
}
