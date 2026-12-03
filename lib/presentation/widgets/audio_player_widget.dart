import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../core/services/audio_service.dart';
import '../../core/utils/date_utils.dart';

/// Reproductor de la nota de voz (play/pausa + barra de progreso).
class AudioPlayerWidget extends StatefulWidget {
  const AudioPlayerWidget({super.key, required this.ruta});

  final String ruta;

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioService _audio = AudioService();
  final List<StreamSubscription<dynamic>> _subs = [];

  PlayerState _estado = PlayerState.stopped;
  Duration _posicion = Duration.zero;
  Duration _duracion = Duration.zero;

  @override
  void initState() {
    super.initState();
    _subs.addAll([
      _audio.player.onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _estado = s);
      }),
      _audio.player.onPositionChanged.listen((d) {
        if (mounted) setState(() => _posicion = d);
      }),
      _audio.player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duracion = d);
      }),
      _audio.player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _posicion = Duration.zero);
      }),
    ]);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _audio.liberar();
    super.dispose();
  }

  Future<void> _alternar() async {
    if (_estado == PlayerState.playing) {
      await _audio.pausar();
    } else if (_estado == PlayerState.paused) {
      await _audio.reanudar();
    } else {
      await _audio.reproducir(widget.ruta);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (!File(widget.ruta).existsSync()) {
      return const ListTile(
        leading: Icon(Icons.mic_off),
        title: Text('Nota de voz no disponible'),
      );
    }
    final max = _duracion.inMilliseconds > 0 ? _duracion.inMilliseconds.toDouble() : 1.0;
    final valor = _posicion.inMilliseconds.toDouble().clamp(0.0, max);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton.filled(
              onPressed: _alternar,
              icon: Icon(_estado == PlayerState.playing ? Icons.pause : Icons.play_arrow),
            ),
            Expanded(
              child: Slider(
                value: valor,
                max: max,
                onChanged: (v) => _audio.irA(Duration(milliseconds: v.toInt())),
              ),
            ),
            Text(
              '${FechaUtils.formatearMmSs(_posicion)} / ${FechaUtils.formatearMmSs(_duracion)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
