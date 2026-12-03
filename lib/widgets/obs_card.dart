import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/catalogos.dart';
import '../models/observacion.dart';

class ObsCard extends StatelessWidget {
  final Observacion obs;
  final VoidCallback onTap;
  const ObsCard({super.key, required this.obs, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cat = Catalogos.categoria(obs.categoria);
    final cond = Catalogos.condicion(obs.condicionesCielo);
    final lugar = obs.ubicacionTexto?.isNotEmpty == true
        ? obs.ubicacionTexto!
        : obs.tieneGps
            ? '${obs.lat!.toStringAsFixed(4)}, ${obs.lng!.toStringAsFixed(4)}'
            : 'Sin ubicación';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Miniatura(obs: obs, color: cat.color, icono: cat.icono),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(obs.titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(DateFormat("d MMM yyyy · h:mm a").format(obs.fechaHora),
                        style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(obs.tieneGps ? Icons.gps_fixed : Icons.place_outlined,
                            size: 14, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(lugar,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tt.bodySmall),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Icon(cond.icono, size: 20, color: cond.color),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (obs.fotoPath != null)
                        Icon(Icons.photo_camera, size: 14, color: cs.onSurfaceVariant),
                      if (obs.audioPath != null)
                        Icon(Icons.mic, size: 14, color: cs.onSurfaceVariant),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Miniatura extends StatelessWidget {
  final Observacion obs;
  final Color color;
  final IconData icono;
  const _Miniatura({required this.obs, required this.color, required this.icono});

  @override
  Widget build(BuildContext context) {
    const tam = 56.0;
    if (obs.fotoPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(obs.fotoPath!),
          width: tam,
          height: tam,
          fit: BoxFit.cover,
          cacheWidth: 168, // miniatura: ahorra memoria
          errorBuilder: (_, _, _) => _icono(tam),
        ),
      );
    }
    return _icono(tam);
  }

  Widget _icono(double tam) => Container(
        width: tam,
        height: tam,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icono, color: color, size: 28),
      );
}
