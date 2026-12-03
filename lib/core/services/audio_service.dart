// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';

import '../utils/file_utils.dart';
import 'permission_service.dart';

/// Grabación y reproducción de notas de voz (.m4a) 100% locales.
/// Cada widget crea su propia instancia y debe llamar a [liberar].
class AudioService {
  AudioRecorder? _recorder;
  AudioRecorder get _rec => _recorder ??= AudioRecorder();

  final AudioPlayer player = AudioPlayer();
  String? _rutaActual;

  // ---------- Grabación ----------
  Future<bool> iniciarGrabacion() async {
    if (!await PermissionService.microfono()) return false;
    final ruta = await FileUtils.nuevaRutaAudio();
    await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: ruta);
    _rutaActual = ruta;
    return true;
  }

  /// Detiene la grabación y devuelve la ruta del archivo.
  Future<String?> detenerGrabacion() async {
    final ruta = await _rec.stop();
    return ruta ?? _rutaActual;
  }

  Future<void> cancelarGrabacion() async {
    try {
      await _rec.cancel();
    } catch (_) {}
    await FileUtils.eliminarArchivo(_rutaActual);
    _rutaActual = null;
  }

  // ---------- Reproducción ----------
  Future<void> reproducir(String ruta) => player.play(DeviceFileSource(ruta));
  Future<void> pausar() => player.pause();
  Future<void> reanudar() => player.resume();
  Future<void> detenerReproduccion() => player.stop();
  Future<void> irA(Duration posicion) => player.seek(posicion);

  Future<void> liberar() async {
    await _recorder?.dispose();
    await player.dispose();
  }
}
