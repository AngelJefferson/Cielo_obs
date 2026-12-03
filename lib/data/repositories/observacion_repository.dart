// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816

import 'package:sqflite/sqflite.dart';

import '../../core/constants/db_constants.dart';
import '../../core/utils/date_utils.dart';
import '../database/app_database.dart';
import '../models/observacion.dart';



class ObservacionRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<int> insertar(Observacion o) async {
    final db = await _db;
    return db.insert(DbConstants.tObservacion, o.toMap());
  }

  Future<int> actualizar(Observacion o) async {
    final db = await _db;
    return db.update(
      DbConstants.tObservacion,
      o.toMap(),
      where: '${DbConstants.cId} = ?',
      whereArgs: [o.id],
    );
  }

  Future<int> eliminar(int id) async {
    final db = await _db;
    return db.delete(
      DbConstants.tObservacion,
      where: '${DbConstants.cId} = ?',
      whereArgs: [id],
    );
  }

  Future<Observacion?> obtenerPorId(int id) async {
    final db = await _db;
    final filas = await db.query(
      DbConstants.tObservacion,
      where: '${DbConstants.cId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return filas.isEmpty ? null : Observacion.fromMap(filas.first);
  }

  
  Future<List<Observacion>> obtenerTodas({
    DateTime? desde,
    DateTime? hasta,
    String? categoria,
    String? lugar,
  }) async {
    final db = await _db;
    final condiciones = <String>[];
    final args = <Object?>[];

    if (desde != null) {
      condiciones.add('${DbConstants.cFechaHora} >= ?');
      args.add(FechaUtils.aIso(FechaUtils.inicioDelDia(desde)));
    }
    if (hasta != null) {
      condiciones.add('${DbConstants.cFechaHora} <= ?');
      args.add(FechaUtils.aIso(FechaUtils.finDelDia(hasta)));
    }
    if (categoria != null && categoria.isNotEmpty) {
      condiciones.add('${DbConstants.cCategoria} = ?');
      args.add(categoria);
    }
    if (lugar != null && lugar.trim().isNotEmpty) {
      condiciones.add('${DbConstants.cUbicacionTexto} LIKE ?');
      args.add('%${lugar.trim()}%');
    }

    final filas = await db.query(
      DbConstants.tObservacion,
      where: condiciones.isEmpty ? null : condiciones.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: '${DbConstants.cFechaHora} DESC',
    );
    return filas.map(Observacion.fromMap).toList();
  }

  
  
  Future<void> borrarTodo() async {
    final db = await _db;
    await db.delete(DbConstants.tObservacion);
    try {
      await db.delete('sqlite_sequence',
          where: 'name = ?', whereArgs: [DbConstants.tObservacion]);
      await db.execute('VACUUM');
    } catch (_) {}
  }
}
