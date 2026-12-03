import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../data/db.dart';
import '../data/media_store.dart';
import '../models/perfil.dart';
import '../services/app_state.dart';

class ProfileEditScreen extends StatefulWidget {
  final Perfil? perfil;
  const ProfileEditScreen({super.key, this.perfil});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.perfil?.nombre);
  late final _apellido = TextEditingController(text: widget.perfil?.apellido);
  late final _matricula =
      TextEditingController(text: widget.perfil?.matricula ?? AppConfig.matricula);
  late final _frase =
      TextEditingController(text: widget.perfil?.frase ?? AppConfig.fraseDefault);
  late String? _foto = widget.perfil?.fotoPath;
  bool _guardando = false;

  @override
  void dispose() {
    for (final c in [_nombre, _apellido, _matricula, _frase]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFoto(ImageSource src) async {
    final x = await ImagePicker().pickImage(source: src, maxWidth: 800, imageQuality: 85);
    if (x != null) setState(() => _foto = x.path);
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    var foto = _foto;
    final anterior = widget.perfil?.fotoPath;
    if (foto != null && foto != anterior) {
      foto = await MediaStore.importar(foto, prefijo: 'perfil');
    }
    if (anterior != null && anterior != foto) await MediaStore.borrar(anterior);

    await Db.instance.guardarPerfil(Perfil(
      nombre: _nombre.text.trim(),
      apellido: _apellido.text.trim(),
      matricula: _matricula.text.trim(),
      fotoPath: foto,
      frase: _frase.text.trim(),
    ));
    AppState.notificarCambio();
    if (mounted) Navigator.pop(context);
  }

  String? _requerido(String? v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil del observador')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: cs.surfaceContainerHigh,
                backgroundImage: _foto != null ? FileImage(File(_foto!)) : null,
                child: _foto == null ? const Icon(Icons.person, size: 60) : null,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () => _elegirFoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Cámara'),
                ),
                TextButton.icon(
                  onPressed: () => _elegirFoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nombre *'),
              validator: _requerido,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _apellido,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Apellido *'),
              validator: _requerido,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _matricula,
              decoration: const InputDecoration(labelText: 'Matrícula *'),
              validator: _requerido,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _frase,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: 'Frase motivadora', alignLabelWithHint: true),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar perfil'),
            ),
          ],
        ),
      ),
    );
  }
}
