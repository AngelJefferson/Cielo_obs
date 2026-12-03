// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import 'package:geolocator/geolocator.dart';

import 'permission_service.dart';

/// Resultado de pedir la ubicación (con o sin error).
class UbicacionResultado {
  const UbicacionResultado.ok(this.lat, this.lng) : error = null;
  const UbicacionResultado.error(this.error)
      : lat = null,
        lng = null;

  final double? lat;
  final double? lng;
  final String? error;

  bool get exito => error == null && lat != null && lng != null;
}

/// Obtiene el GPS del dispositivo. Funciona sin internet.
class LocationService {
  LocationService._();

  static Future<UbicacionResultado> obtenerActual() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const UbicacionResultado.error(
          'El GPS está desactivado. Actívalo o escribe la ubicación manualmente.',
        );
      }
      if (!await PermissionService.ubicacion()) {
        return const UbicacionResultado.error(
          'Permiso de ubicación denegado. Escribe la ubicación manualmente.',
        );
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      return UbicacionResultado.ok(pos.latitude, pos.longitude);
    } catch (_) {
      return const UbicacionResultado.error(
        'No se pudo obtener la ubicación. Escribe la ubicación manualmente.',
      );
    }
  }
}