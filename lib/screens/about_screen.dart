import 'dart:io';

import 'package:flutter/material.dart';

import '../config.dart';
import '../data/db.dart';
import '../models/perfil.dart';
import '../services/app_state.dart';
import '../widgets/sky_background.dart';
import '../widgets/wipe_dialog.dart';
import 'profile_edit_screen.dart';

/// Sección "Acerca de": datos del observador + información de la app.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  Perfil? _perfil;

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
    final p = await Db.instance.perfil();
    if (mounted) setState(() => _perfil = p);
  }

  Future<void> _editar() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProfileEditScreen(perfil: _perfil)));
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final p = _perfil;
    final foto = p?.fotoPath != null && File(p!.fotoPath!).existsSync() ? p.fotoPath : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Acerca de'),
        actions: [
          IconButton(
              tooltip: 'Editar perfil', onPressed: _editar, icon: const Icon(Icons.edit)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SkyBackground(
            radius: 20,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 58,
                    backgroundColor: cs.secondary,
                    child: CircleAvatar(
                      radius: 54,
                      backgroundColor: cs.surfaceContainerHigh,
                      backgroundImage: foto != null ? FileImage(File(foto)) : null,
                      child: foto == null
                          ? Icon(Icons.person, size: 56, color: cs.onSurfaceVariant)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    p?.nombreCompleto.isNotEmpty == true ? p!.nombreCompleto : 'Observador sin configurar',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Chip(
                    avatar: const Icon(Icons.badge_outlined, size: 18),
                    label: Text('Matrícula: ${p?.matricula.isNotEmpty == true ? p!.matricula : '—'}'),
                  ),
                  if (p == null) ...[
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      onPressed: _editar,
                      icon: const Icon(Icons.person_add),
                      label: const Text('Configurar mi perfil'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote, color: cs.secondary, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p?.frase.isNotEmpty == true ? p!.frase : AppConfig.fraseDefault,
                      style: tt.titleMedium?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.nightlight_round),
                  title: const Text(AppConfig.appLabel),
                  subtitle: const Text('Versión ${AppConfig.version}'),
                ),
                const ListTile(
                  leading: Icon(Icons.offline_pin),
                  title: Text('Funciona sin internet'),
                  subtitle: Text('Base de datos SQLite y archivos guardados solo en este teléfono.'),
                ),
                const ListTile(
                  leading: Icon(Icons.flag_outlined),
                  title: Text('Observaciones del cielo · República Dominicana'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: cs.errorContainer.withValues(alpha: 0.35),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Icon(Icons.shield_outlined, color: cs.error),
                    const SizedBox(width: 8),
                    Text('Privacidad', style: tt.titleMedium),
                  ]),
                  const SizedBox(height: 8),
                  const Text(
                      'Al terminar la jornada usa “Borrar todo” para eliminar observaciones, '
                      'fotos, audios y perfil de este dispositivo.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: cs.error, foregroundColor: cs.onError),
                    onPressed: () => mostrarBorrarTodo(context),
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('Borrar todo'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
