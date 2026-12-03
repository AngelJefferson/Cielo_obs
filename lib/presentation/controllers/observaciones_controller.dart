import 'package:flutter/material.dart';

import '../../core/utils/file_utils.dart';
import '../../data/models/observacion.dart';
import '../../data/repositories/observacion_repository.dart';


class ObservacionesController extends ChangeNotifier {
  ObservacionesController({ObservacionRepository? repositorio})
      : _repo = repositorio ?? ObservacionRepository();

  final ObservacionRepository _repo;

  List<Observacion> observaciones = [];
  bool cargando = false;

  
  DateTime? desde;
  DateTime? hasta;
  String? categoria;
  String lugar = '';

  bool get hayFiltros =>
      desde != null ||
      hasta != null ||
      categoria != null ||
      lugar.trim().isNotEmpty;

  Future<void> cargar() async {
    cargando = true;
    notifyListeners();
    observaciones = await _repo.obtenerTodas(
      desde: desde,
      hasta: hasta,
      categoria: categoria,
      lugar: lugar,
    );
    cargando = false;
    notifyListeners();
  }

  Future<void> setRangoFechas(DateTimeRange? rango) {
    desde = rango?.start;
    hasta = rango?.end;
    return cargar();
  }

  Future<void> setCategoria(String? valor) {
    categoria = valor;
    return cargar();
  }

  Future<void> setLugar(String valor) {
    lugar = valor;
    return cargar();
  }

  Future<void> limpiarFiltros() {
    desde = null;
    hasta = null;
    categoria = null;
    lugar = '';
    return cargar();
  }

  Future<Observacion?> obtenerPorId(int id) => _repo.obtenerPorId(id);

  /// Inserta si es nueva, actualiza si ya tiene id.
  Future<void> guardar(Observacion o) async {
    if (o.id == null) {
      await _repo.insertar(o);
    } else {
      await _repo.actualizar(o);
    }
    await cargar();
  }

  
  Future<void> eliminar(Observacion o) async {
    if (o.id != null) await _repo.eliminar(o.id!);
    await FileUtils.eliminarArchivo(o.fotoPath);
    await FileUtils.eliminarArchivo(o.audioPath);
    await cargar();
  }

  
  Future<void> borrarTodo() async {
    await _repo.borrarTodo();
    await FileUtils.borrarFotosYAudios();
    desde = null;
    hasta = null;
    categoria = null;
    lugar = '';
    await cargar();
  }
}
