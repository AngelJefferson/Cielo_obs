import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manejo de archivos locales (fotos, audios, foto de perfil).
/// Todo se guarda en el almacenamiento interno de la app.
class FileUtils {
  FileUtils._();

  static Future<Directory> _subdir(String nombre) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, nombre));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<Directory> dirFotos() => _subdir('fotos');
  static Future<Directory> dirAudios() => _subdir('audios');
  static Future<Directory> dirPerfil() => _subdir('perfil');

  static String _nombreUnico(String prefijo, String extension) =>
      '${prefijo}_${DateTime.now().microsecondsSinceEpoch}$extension';

  /// Copia un archivo (ej. foto de la cámara) a la carpeta interna de fotos.
  static Future<String> copiarAFotos(String origen) =>
      _copiar(origen, dirFotos, 'foto');

  /// Copia la foto de perfil a la carpeta de perfil.
  static Future<String> copiarAPerfil(String origen) =>
      _copiar(origen, dirPerfil, 'perfil');

  static Future<String> _copiar(
    String origen,
    Future<Directory> Function() dirFn,
    String prefijo,
  ) async {
    final dir = await dirFn();
    var ext = p.extension(origen);
    if (ext.isEmpty) ext = '.jpg';
    final destino = p.join(dir.path, _nombreUnico(prefijo, ext));
    await File(origen).copy(destino);
    return destino;
  }

  /// Ruta nueva para una grabación de voz (.m4a).
  static Future<String> nuevaRutaAudio() async {
    final dir = await dirAudios();
    return p.join(dir.path, _nombreUnico('audio', '.m4a'));
  }

  static Future<void> eliminarArchivo(String? ruta) async {
    if (ruta == null || ruta.isEmpty) return;
    try {
      final f = File(ruta);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Si no se puede borrar, no rompemos el flujo.
    }
  }

  static Future<void> _vaciarCarpeta(Directory dir) async {
    if (!await dir.exists()) return;
    await for (final entidad in dir.list()) {
      try {
        await entidad.delete(recursive: true);
      } catch (_) {}
    }
  }

  /// Función de seguridad: elimina TODAS las fotos y audios de observaciones.
  /// (La foto de perfil se conserva.)
  static Future<void> borrarFotosYAudios() async {
    await _vaciarCarpeta(await dirFotos());
    await _vaciarCarpeta(await dirAudios());
  }
}
