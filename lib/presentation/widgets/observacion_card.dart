import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/observacion.dart';

/// Tarjeta de una observación en el listado.
class ObservacionCard extends StatelessWidget {
  const ObservacionCard({super.key, required this.observacion, required this.onTap});

  final Observacion observacion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final o = observacion;
    final lugar = o.ubicacionTexto?.trim().isNotEmpty == true
        ? o.ubicacionTexto!
        : (o.tieneGps ? 'GPS: ${o.lat!.toStringAsFixed(4)}, ${o.lng!.toStringAsFixed(4)}' : 'Sin ubicación');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _miniatura(cs),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(FechaUtils.formatearFechaHora(o.fechaHora),
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Row(children: [
                      Icon(Icons.place, size: 14, color: cs.secondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(lugar,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                    ]),
                    const SizedBox(height: 2),
                    Text(o.categoria,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.primary)),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (o.audioPath != null) Icon(Icons.mic, size: 18, color: cs.secondary),
                  if (o.tieneGps) Icon(Icons.gps_fixed, size: 18, color: cs.secondary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniatura(ColorScheme cs) {
    final icono = Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(AppConstants.iconoCategoria(observacion.categoria), color: cs.primary, size: 30),
    );
    final foto = observacion.fotoPath;
    if (foto == null || !File(foto).existsSync()) return icono;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(File(foto),
          width: 60, height: 60, fit: BoxFit.cover, cacheWidth: 180, errorBuilder: (_, __, ___) => icono),
    );
  }
}
