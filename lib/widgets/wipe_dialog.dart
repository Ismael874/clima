import 'package:flutter/material.dart';

import '../data/db.dart';
import '../services/app_state.dart';

/// Diálogo de "Borrar Todo". Pide escribir BORRAR para evitar toques accidentales.
Future<void> mostrarBorrarTodo(BuildContext context) async {
  final total = await Db.instance.contar();
  if (!context.mounted) return;

  final confirmado = await showDialog<bool>(
    context: context,
    builder: (_) => _BorrarTodoDialog(total: total),
  );
  if (confirmado != true || !context.mounted) return;

  await AppState.borrarTodo();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
    content: Text('🧹 Dispositivo limpio: se eliminaron todos los datos.'),
  ));
}

class _BorrarTodoDialog extends StatefulWidget {
  final int total;
  const _BorrarTodoDialog({required this.total});

  @override
  State<_BorrarTodoDialog> createState() => _BorrarTodoDialogState();
}

class _BorrarTodoDialogState extends State<_BorrarTodoDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = _ctrl.text.trim().toUpperCase() == 'BORRAR';
    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: cs.error, size: 40),
      title: const Text('¿Borrar todo?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Se eliminarán de forma permanente de este dispositivo:\n'
              '• ${widget.total} observación(es)\n'
              '• Todas las fotos y notas de voz\n'
              '• El perfil del observador\n\n'
              'Esta acción no se puede deshacer.'),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Escribe BORRAR para confirmar'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
            minimumSize: const Size(0, 44),
          ),
          onPressed: ok ? () => Navigator.pop(context, true) : null,
          icon: const Icon(Icons.delete_forever),
          label: const Text('Borrar todo'),
        ),
      ],
    );
  }
}
