// Angel Jefferson Sanchez Ventura
// Matricula: 2021-1816

import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/models/observacion.dart';
import '../../controllers/observaciones_controller.dart';
import '../../widgets/audio_recorder_widget.dart';

/// Formulario para crear o editar una observación.
class ObservacionFormScreen extends StatefulWidget {
  const ObservacionFormScreen({super.key, required this.controller, this.observacion});

  final ObservacionesController controller;
  final Observacion? observacion; // null = nueva

  @override
  State<ObservacionFormScreen> createState() => _ObservacionFormScreenState();
}

class _ObservacionFormScreenState extends State<ObservacionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _tituloCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _ubicacionCtrl;
  late final TextEditingController _duracionCtrl;

  late DateTime _fecha;
  String? _categoria;
  String? _condiciones;
  String _unidad = 'seg';
  double? _lat;
  double? _lng;
  String? _fotoPath;
  String? _audioPath;

  bool _obteniendoGps = false;
  bool _guardando = false;

  bool get _esEdicion => widget.observacion != null;

  @override
  void initState() {
    super.initState();
    final o = widget.observacion;
    _tituloCtrl = TextEditingController(text: o?.titulo ?? '');
    _descripcionCtrl = TextEditingController(text: o?.descripcion ?? '');
    _ubicacionCtrl = TextEditingController(text: o?.ubicacionTexto ?? '');

    var duracionTexto = '';
    if (o?.duracionSeg != null) {
      final s = o!.duracionSeg!;
      if (s >= 60 && s % 60 == 0) {
        duracionTexto = '${s ~/ 60}';
        _unidad = 'min';
      } else {
        duracionTexto = '$s';
      }
    }
    _duracionCtrl = TextEditingController(text: duracionTexto);

    _fecha = o?.fechaHora ?? DateTime.now();
    _categoria = o?.categoria ?? AppConstants.categorias.first;
    _condiciones = o?.condicionesCielo ?? AppConstants.condicionesCielo.first;
    _lat = o?.lat;
    _lng = o?.lng;
    _fotoPath = o?.fotoPath;
    _audioPath = o?.audioPath;
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    _ubicacionCtrl.dispose();
    _duracionCtrl.dispose();
    super.dispose();
  }

  // ---------- Acciones ----------
  Future<void> _elegirFechaHora() async {
    final ahora = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha.isAfter(ahora) ? ahora : _fecha,
      firstDate: DateTime(2000),
      lastDate: ahora,
    );
    if (fecha == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fecha),
    );
    if (hora == null) return;
    setState(() {
      _fecha = DateTime(fecha.year, fecha.month, fecha.day, hora.hour, hora.minute);
    });
  }

  Future<void> _obtenerGps() async {
    setState(() => _obteniendoGps = true);
    final r = await LocationService.obtenerActual();
    if (!mounted) return;
    setState(() {
      _obteniendoGps = false;
      if (r.exito) {
        _lat = r.lat;
        _lng = r.lng;
      }
    });
    if (!r.exito) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.error ?? 'Error de GPS')));
    }
  }

  Future<void> _elegirFoto({required bool camara}) async {
    final ruta = camara ? await MediaService.tomarFoto() : await MediaService.elegirDeGaleria();
    if (ruta == null || !mounted) return;
    // Si había una foto nueva (no la original) sin guardar, se descarta.
    if (_fotoPath != null && _fotoPath != widget.observacion?.fotoPath) {
      await FileUtils.eliminarArchivo(_fotoPath);
    }
    setState(() => _fotoPath = ruta);
  }

  Future<void> _quitarFoto() async {
    if (_fotoPath != null && _fotoPath != widget.observacion?.fotoPath) {
      await FileUtils.eliminarArchivo(_fotoPath);
    }
    setState(() => _fotoPath = null);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final textoDuracion = _duracionCtrl.text.trim();
    int? duracionSeg;
    if (textoDuracion.isNotEmpty) {
      duracionSeg = int.parse(textoDuracion) * (_unidad == 'min' ? 60 : 1);
    }

    final original = widget.observacion;
    final obs = Observacion(
      id: original?.id,
      titulo: _tituloCtrl.text.trim(),
      fechaHora: _fecha,
      lat: _lat,
      lng: _lng,
      ubicacionTexto: _ubicacionCtrl.text.trim().isEmpty ? null : _ubicacionCtrl.text.trim(),
      duracionSeg: duracionSeg,
      categoria: _categoria!,
      condicionesCielo: _condiciones!,
      descripcion: _descripcionCtrl.text.trim().isEmpty ? null : _descripcionCtrl.text.trim(),
      fotoPath: _fotoPath,
      audioPath: _audioPath,
      creadoEn: original?.creadoEn ?? DateTime.now(),
    );

    await widget.controller.guardar(obs);

    // Limpieza de archivos que fueron reemplazados o quitados.
    if (original != null) {
      if (original.fotoPath != null && original.fotoPath != _fotoPath) {
        await FileUtils.eliminarArchivo(original.fotoPath);
      }
      if (original.audioPath != null && original.audioPath != _audioPath) {
        await FileUtils.eliminarArchivo(original.audioPath);
      }
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  // ---------- UI ----------
  InputDecoration _deco(String etiqueta, IconData icono, {String? hint}) => InputDecoration(
        labelText: etiqueta,
        hintText: hint,
        prefixIcon: Icon(icono),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  Widget _seccion(String texto) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          texto,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar observación' : 'Nueva observación')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _seccion('DATOS PRINCIPALES'),
            TextFormField(
              controller: _tituloCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: _deco('Título *', Icons.title, hint: 'Ej.: Halo solar, Nube lenticular'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'El título es obligatorio' : null,
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Fecha y hora'),
                subtitle: Text(FechaUtils.formatearFechaHora(_fecha)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _elegirFechaHora,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              isExpanded: true,
              decoration: _deco('Categoría *', Icons.category),
              items: AppConstants.categorias
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _categoria = v),
              validator: (v) => v == null ? 'Selecciona una categoría' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _condiciones,
              isExpanded: true,
              decoration: _deco('Condiciones del cielo *', Icons.cloud_queue),
              items: AppConstants.condicionesCielo
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Row(children: [
                          Icon(AppConstants.iconoCondicion(e), size: 18),
                          const SizedBox(width: 8),
                          Text(e),
                        ]),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _condiciones = v),
              validator: (v) => v == null ? 'Selecciona las condiciones' : null,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _duracionCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _deco('Duración estimada', Icons.timer_outlined),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = int.tryParse(v.trim());
                      return (n == null || n < 0) ? 'Número inválido' : null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _unidad,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    items: AppConstants.unidadesDuracion
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _unidad = v ?? 'seg'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcionCtrl,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: _deco(
                'Descripción detallada',
                Icons.notes,
                hint: 'Qué viste, dirección en el cielo (N/S/E/O) y altura estimada',
              ),
            ),

            _seccion('UBICACIÓN'),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.gps_fixed, color: (_lat != null) ? cs.primary : cs.onSurface),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _lat != null
                              ? 'Lat ${_lat!.toStringAsFixed(5)}, Lng ${_lng!.toStringAsFixed(5)}'
                              : 'GPS no capturado (opcional)',
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _obteniendoGps ? null : _obtenerGps,
                          icon: _obteniendoGps
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.my_location),
                          label: Text(_obteniendoGps ? 'Buscando...' : 'Obtener GPS'),
                        ),
                      ),
                      if (_lat != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Quitar GPS',
                          onPressed: () => setState(() {
                            _lat = null;
                            _lng = null;
                          }),
                          icon: const Icon(Icons.location_off),
                        ),
                      ],
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ubicacionCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _deco(
                'Ubicación en texto',
                Icons.place_outlined,
                hint: 'Sector / municipio / provincia',
              ),
            ),

            _seccion('FOTO (OPCIONAL)'),
            if (_fotoPath != null && File(_fotoPath!).existsSync())
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(File(_fotoPath!),
                        height: 200, width: double.infinity, fit: BoxFit.cover, cacheWidth: 900),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IconButton.filled(
                      onPressed: _quitarFoto,
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
              ),
            if (_fotoPath != null) const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _elegirFoto(camara: true),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Cámara'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _elegirFoto(camara: false),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
              ),
            ]),

            _seccion('NOTA DE VOZ (OPCIONAL)'),
            AudioRecorderWidget(
              rutaInicial: _audioPath,
              onChanged: (ruta) => _audioPath = ruta,
            ),

            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.save),
              label: Text(_guardando ? 'Guardando...' : 'Guardar observación'),
            ),
          ],
        ),
      ),
    );
  }
}