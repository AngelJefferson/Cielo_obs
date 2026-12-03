import 'package:intl/intl.dart';

/// Utilidades de fecha/hora. (Se llama FechaUtils para no chocar con
/// la clase DateUtils de Flutter.)
class FechaUtils {
  FechaUtils._();

  static final DateFormat _fecha = DateFormat('dd/MM/yyyy');
  static final DateFormat _fechaHora = DateFormat('dd/MM/yyyy  hh:mm a');

  static String formatearFecha(DateTime d) => _fecha.format(d);
  static String formatearFechaHora(DateTime d) => _fechaHora.format(d);

  /// Guardamos las fechas como texto ISO-8601 (ordenable en SQLite).
  static String aIso(DateTime d) => d.toIso8601String();
  static DateTime deIso(String s) => DateTime.parse(s);

  static DateTime inicioDelDia(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime finDelDia(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  /// 45 -> "45 s" | 150 -> "2 min 30 s" | 120 -> "2 min"
  static String formatearDuracion(int? segundos) {
    if (segundos == null) return 'No especificada';
    if (segundos < 60) return '$segundos s';
    final min = segundos ~/ 60;
    final seg = segundos % 60;
    return seg == 0 ? '$min min' : '$min min $seg s';
  }

  /// 03:07 para mostrar el tiempo de grabación/reproducción.
  static String formatearMmSs(Duration d) {
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }
}
