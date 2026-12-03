// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import 'package:permission_handler/permission_handler.dart';

/// Solicitud centralizada de permisos en tiempo de ejecución.
class PermissionService {
  PermissionService._();

  static Future<bool> _pedir(Permission permiso) async {
    var estado = await permiso.status;
    if (estado.isGranted) return true;
    estado = await permiso.request();
    return estado.isGranted;
  }

  static Future<bool> camara() => _pedir(Permission.camera);
  static Future<bool> microfono() => _pedir(Permission.microphone);
  static Future<bool> ubicacion() => _pedir(Permission.locationWhenInUse);

  /// Para cuando el usuario negó el permiso de forma permanente.
  static Future<bool> abrirAjustes() => openAppSettings();
}
