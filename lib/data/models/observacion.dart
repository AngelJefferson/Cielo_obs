// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import '../../core/constants/db_constants.dart';
import '../../core/utils/date_utils.dart';


class Observacion {
  const Observacion({
    this.id,
    required this.titulo,
    required this.fechaHora,
    this.lat,
    this.lng,
    this.ubicacionTexto,
    this.duracionSeg,
    required this.categoria,
    required this.condicionesCielo,
    this.descripcion,
    this.fotoPath,
    this.audioPath,
    required this.creadoEn,
  });

  final int? id;
  final String titulo;
  final DateTime fechaHora;
  final double? lat;
  final double? lng;
  final String? ubicacionTexto;
  final int? duracionSeg;
  final String categoria;
  final String condicionesCielo;
  final String? descripcion;
  final String? fotoPath;
  final String? audioPath;
  final DateTime creadoEn;

  bool get tieneGps => lat != null && lng != null;

  Map<String, Object?> toMap() => {
        if (id != null) DbConstants.cId: id,
        DbConstants.cTitulo: titulo,
        DbConstants.cFechaHora: FechaUtils.aIso(fechaHora),
        DbConstants.cLat: lat,
        DbConstants.cLng: lng,
        DbConstants.cUbicacionTexto: ubicacionTexto,
        DbConstants.cDuracionSeg: duracionSeg,
        DbConstants.cCategoria: categoria,
        DbConstants.cCondicionesCielo: condicionesCielo,
        DbConstants.cDescripcion: descripcion,
        DbConstants.cFotoPath: fotoPath,
        DbConstants.cAudioPath: audioPath,
        DbConstants.cCreadoEn: FechaUtils.aIso(creadoEn),
      };

  factory Observacion.fromMap(Map<String, Object?> m) => Observacion(
        id: m[DbConstants.cId] as int?,
        titulo: m[DbConstants.cTitulo] as String,
        fechaHora: FechaUtils.deIso(m[DbConstants.cFechaHora] as String),
        lat: (m[DbConstants.cLat] as num?)?.toDouble(),
        lng: (m[DbConstants.cLng] as num?)?.toDouble(),
        ubicacionTexto: m[DbConstants.cUbicacionTexto] as String?,
        duracionSeg: m[DbConstants.cDuracionSeg] as int?,
        categoria: m[DbConstants.cCategoria] as String,
        condicionesCielo: m[DbConstants.cCondicionesCielo] as String,
        descripcion: m[DbConstants.cDescripcion] as String?,
        fotoPath: m[DbConstants.cFotoPath] as String?,
        audioPath: m[DbConstants.cAudioPath] as String?,
        creadoEn: FechaUtils.deIso(m[DbConstants.cCreadoEn] as String),
      );

  /// Versión para compartir/exportar (sin rutas locales ni id).
  Map<String, Object?> toJson() => {
        'titulo': titulo,
        'fecha_hora': FechaUtils.aIso(fechaHora),
        'lat': lat,
        'lng': lng,
        'ubicacion_texto': ubicacionTexto,
        'duracion_seg': duracionSeg,
        'categoria': categoria,
        'condiciones_cielo': condicionesCielo,
        'descripcion': descripcion,
      };
}
