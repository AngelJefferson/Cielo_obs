import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/audio_service.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/file_utils.dart';
import 'audio_player_widget.dart';

/// Grabador de nota de voz para el formulario.
/// Notifica la ruta del audio (o null si se quita) mediante [onChanged].
class AudioRecorderWidget extends StatefulWidget {
  const AudioRecorderWidget({super.key, this.rutaInicial, required this.onChanged});

  final String? rutaInicial;
  final ValueChanged<String?> onChanged;

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  final AudioService _audio = AudioService();
  Timer? _timer;
  bool _grabando = false;
  int _segundos = 0;
  String? _ruta;

  @override
  void initState() {
    super.initState();
    _ruta = widget.rutaInicial;
  }

  @override
  void dispose() {
    _timer?.cancel();
    () async {
      if (_grabando) await _audio.cancelarGrabacion();
      await _audio.liberar();
    }();
    super.dispose();
  }

  Future<void> _iniciar() async {
    final ok = await _audio.iniciarGrabacion();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Se necesita el permiso de micrófono para grabar.')),
      );
      return;
    }
    setState(() {
      _grabando = true;
      _segundos = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _segundos++);
    });
  }

  Future<void> _detener() async {
    _timer?.cancel();
    final ruta = await _audio.detenerGrabacion();
    if (!mounted) return;
    setState(() {
      _grabando = false;
      _ruta = ruta;
    });
    widget.onChanged(ruta);
  }

  Future<void> _quitar() async {
    // Si era una grabación nueva (no la original) se borra el archivo.
    if (_ruta != null && _ruta != widget.rutaInicial) {
      await FileUtils.eliminarArchivo(_ruta);
    }
    setState(() => _ruta = null);
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_grabando) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          leading: Icon(Icons.fiber_manual_record, color: cs.error),
          title: Text('Grabando...  ${FechaUtils.formatearMmSs(Duration(seconds: _segundos))}'),
          trailing: IconButton.filled(
            onPressed: _detener,
            icon: const Icon(Icons.stop),
          ),
        ),
      );
    }

    if (_ruta != null) {
      return Row(
        children: [
          Expanded(child: AudioPlayerWidget(key: ValueKey(_ruta), ruta: _ruta!)),
          IconButton(
            tooltip: 'Quitar nota de voz',
            onPressed: _quitar,
            icon: Icon(Icons.delete_outline, color: cs.error),
          ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: _iniciar,
      icon: const Icon(Icons.mic),
      label: const Text('Grabar nota de voz'),
    );
  }
}
