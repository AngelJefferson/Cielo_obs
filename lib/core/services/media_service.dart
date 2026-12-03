// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import 'package:image_picker/image_picker.dart';

import '../utils/file_utils.dart';
import 'permission_service.dart';

/// Cámara y galería. Las imágenes se copian al almacenamiento interno
/// y solo se guarda la ruta local en la base de datos.
class MediaService {
  MediaService._();

  static final ImagePicker _picker = ImagePicker();

  /// Toma una foto con la cámara. Devuelve la ruta local o null.
  static Future<String?> tomarFoto() async {
    if (!await PermissionService.camara()) return null;
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (x == null) return null;
    return FileUtils.copiarAFotos(x.path);
  }

  /// Elige una foto de la galería para una observación.
  static Future<String?> elegirDeGaleria() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (x == null) return null;
    return FileUtils.copiarAFotos(x.path);
  }

  /// Elige la foto del observador (perfil) desde la galería.
  static Future<String?> elegirFotoPerfil() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (x == null) return null;
    return FileUtils.copiarAPerfil(x.path);
  }
}
