// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/db_constants.dart';
import '../database/app_database.dart';
import '../models/perfil.dart';


class PerfilRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<Perfil> obtener() async {
    final db = await _db;
    final filas = await db.query(
      DbConstants.tPerfil,
      where: '${DbConstants.cId} = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (filas.isEmpty) {
      return const Perfil(
        nombre: AppConstants.nombreDefault,
        apellido: AppConstants.apellidoDefault,
        matricula: AppConstants.matriculaDefault,
        fotoPath: AppConstants.fotoPerfilAsset,
        frase: AppConstants.fraseDefault,
      );
    }
    return Perfil.fromMap(filas.first);
  }

  Future<void> guardar(Perfil perfil) async {
    final db = await _db;
    await db.insert(
      DbConstants.tPerfil,
      perfil.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
