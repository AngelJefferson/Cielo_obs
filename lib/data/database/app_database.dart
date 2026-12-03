// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/db_constants.dart';


class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final ruta = p.join(await getDatabasesPath(), DbConstants.dbName);
    return openDatabase(
      ruta,
      version: DbConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tObservacion} (
        ${DbConstants.cId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.cTitulo} TEXT NOT NULL,
        ${DbConstants.cFechaHora} TEXT NOT NULL,
        ${DbConstants.cLat} REAL,
        ${DbConstants.cLng} REAL,
        ${DbConstants.cUbicacionTexto} TEXT,
        ${DbConstants.cDuracionSeg} INTEGER,
        ${DbConstants.cCategoria} TEXT NOT NULL,
        ${DbConstants.cCondicionesCielo} TEXT NOT NULL,
        ${DbConstants.cDescripcion} TEXT,
        ${DbConstants.cFotoPath} TEXT,
        ${DbConstants.cAudioPath} TEXT,
        ${DbConstants.cCreadoEn} TEXT NOT NULL
      )
    ''');

    // Índices para que los filtros del listado sean rápidos.
    await db.execute(
        'CREATE INDEX idx_obs_fecha ON ${DbConstants.tObservacion}(${DbConstants.cFechaHora})');
    await db.execute(
        'CREATE INDEX idx_obs_categoria ON ${DbConstants.tObservacion}(${DbConstants.cCategoria})');

    await db.execute('''
      CREATE TABLE ${DbConstants.tPerfil} (
        ${DbConstants.cId} INTEGER PRIMARY KEY,
        ${DbConstants.cNombre} TEXT,
        ${DbConstants.cApellido} TEXT,
        ${DbConstants.cMatricula} TEXT,
        ${DbConstants.cFotoPath} TEXT,
        ${DbConstants.cFrase} TEXT
      )
    ''');

    // Perfil único (un solo registro) con valores por defecto.
    await db.insert(DbConstants.tPerfil, {
      DbConstants.cId: 1,
      DbConstants.cNombre: AppConstants.nombreDefault,
      DbConstants.cApellido: AppConstants.apellidoDefault,
      DbConstants.cMatricula: AppConstants.matriculaDefault,
      DbConstants.cFotoPath: AppConstants.fotoPerfilAsset,
      DbConstants.cFrase: AppConstants.fraseDefault,
    });
  }
}
