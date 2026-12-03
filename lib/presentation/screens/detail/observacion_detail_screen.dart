import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/observacion.dart';
import '../../controllers/observaciones_controller.dart';
import '../../widgets/audio_player_widget.dart';
import '../../widgets/mapa_basico.dart';
import '../form/observacion_form_screen.dart';

/// Detalle completo de una observación.
class ObservacionDetailScreen extends StatefulWidget {
  const ObservacionDetailScreen({super.key, required this.controller, required this.observacion});

  final ObservacionesController controller;
  final Observacion observacion;

  @override
  State<ObservacionDetailScreen> createState() => _ObservacionDetailScreenState();
}

class _ObservacionDetailScreenState extends State<ObservacionDetailScreen> {
  late Observacion _obs;

  @override
  void initState() {
    super.initState();
    _obs = widget.observacion;
  }

  Future<void> _editar() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ObservacionFormScreen(controller: widget.controller, observacion: _obs),
      ),
    );
    if (_obs.id == null) return;
    final actualizada = await widget.controller.obtenerPorId(_obs.id!);
    if (!mounted || actualizada == null) return;
    setState(() => _obs = actualizada);
  }

  Future<void> _eliminar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar observación'),
        content: const Text('Se eliminarán también su foto y su nota de voz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.controller.eliminar(_obs);
    if (!mounted) return;
    Navigator.pop(context);
  }

  /// Exportación opcional: comparte los datos como JSON (texto).
  Future<void> _compartir() async {
    final json = const JsonEncoder.withIndent('  ').convert(_obs.toJson());
    await Share.share(json, subject: 'Observación: ${_obs.titulo}');
  }

  void _verFoto(String ruta) {
    showDialog(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(child: InteractiveViewer(child: Image.file(File(ruta)))),
            Positioned(
              top: 32,
              right: 12,
              child: IconButton.filled(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(IconData icono, String etiqueta, String valor) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiqueta, style: Theme.of(context).textTheme.labelSmall),
                Text(valor, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          t,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final o = _obs;
    final foto = o.fotoPath;
    final hayFoto = foto != null && File(foto).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(tooltip: 'Compartir (JSON)', onPressed: _compartir, icon: const Icon(Icons.share)),
          IconButton(tooltip: 'Editar', onPressed: _editar, icon: const Icon(Icons.edit)),
          IconButton(
            tooltip: 'Eliminar',
            onPressed: _eliminar,
            icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (hayFoto) ...[
            GestureDetector(
              onTap: () => _verFoto(foto),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(File(foto),
                    height: 240, width: double.infinity, fit: BoxFit.cover, cacheWidth: 1000),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(o.titulo,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(
                avatar: Icon(AppConstants.iconoCategoria(o.categoria), size: 18),
                label: Text(o.categoria),
              ),
              Chip(
                avatar: Icon(AppConstants.iconoCondicion(o.condicionesCielo), size: 18),
                label: Text(o.condicionesCielo),
              ),
            ],
          ),
          _titulo('DATOS'),
          _fila(Icons.access_time, 'Fecha y hora', FechaUtils.formatearFechaHora(o.fechaHora)),
          _fila(Icons.timer_outlined, 'Duración estimada', FechaUtils.formatearDuracion(o.duracionSeg)),
          _fila(Icons.notes, 'Descripción',
              (o.descripcion?.trim().isNotEmpty == true) ? o.descripcion! : 'Sin descripción'),
          if (o.audioPath != null) ...[
            _titulo('NOTA DE VOZ'),
            AudioPlayerWidget(ruta: o.audioPath!),
          ],
          _titulo('UBICACIÓN'),
          MapaBasico(lat: o.lat, lng: o.lng, ubicacionTexto: o.ubicacionTexto),
          const SizedBox(height: 16),
          Text(
            'Registrada el ${FechaUtils.formatearFechaHora(o.creadoEn)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
