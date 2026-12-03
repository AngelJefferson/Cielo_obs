/// Nombres de la base de datos, tablas y columnas.
/// Centralizarlos evita errores de tipeo en las consultas SQL.
class DbConstants {
  DbConstants._();

  static const String dbName = 'cielo_obs.db';
  static const int dbVersion = 1;

  // Tablas
  static const String tObservacion = 'observacion';
  static const String tPerfil = 'perfil';

  // Columnas comunes
  static const String cId = 'id';
  static const String cFotoPath = 'foto_path';

  // Tabla observacion
  static const String cTitulo = 'titulo';
  static const String cFechaHora = 'fecha_hora';
  static const String cLat = 'lat';
  static const String cLng = 'lng';
  static const String cUbicacionTexto = 'ubicacion_texto';
  static const String cDuracionSeg = 'duracion_seg';
  static const String cCategoria = 'categoria';
  static const String cCondicionesCielo = 'condiciones_cielo';
  static const String cDescripcion = 'descripcion';
  static const String cAudioPath = 'audio_path';
  static const String cCreadoEn = 'creado_en';

  // Tabla perfil
  static const String cNombre = 'nombre';
  static const String cApellido = 'apellido';
  static const String cMatricula = 'matricula';
  static const String cFrase = 'frase';
}
