import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Mapa básico con el punto de la observación.
/// - Con GPS e internet: muestra el mapa (OpenStreetMap).
/// - Sin internet: muestra las coordenadas (la app sigue funcionando offline).
/// - Sin GPS: muestra el texto de ubicación.
class MapaBasico extends StatefulWidget {
  const MapaBasico({super.key, this.lat, this.lng, this.ubicacionTexto});

  final double? lat;
  final double? lng;
  final String? ubicacionTexto;

  @override
  State<MapaBasico> createState() => _MapaBasicoState();
}

class _MapaBasicoState extends State<MapaBasico> {
  bool? _hayInternet; // null = comprobando

  bool get _tieneGps => widget.lat != null && widget.lng != null;

  @override
  void initState() {
    super.initState();
    if (_tieneGps) _comprobarInternet();
  }

  Future<void> _comprobarInternet() async {
    bool ok = false;
    try {
      final r = await InternetAddress.lookup('tile.openstreetmap.org')
          .timeout(const Duration(seconds: 3));
      ok = r.isNotEmpty && r.first.rawAddress.isNotEmpty;
    } catch (_) {
      ok = false;
    }
    if (mounted) setState(() => _hayInternet = ok);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final texto = widget.ubicacionTexto?.trim() ?? '';

    if (!_tieneGps) {
      return _tarjeta(
        icono: Icons.place,
        titulo: texto.isNotEmpty ? texto : 'Sin ubicación registrada',
        subtitulo: texto.isNotEmpty ? 'Ubicación escrita manualmente' : null,
      );
    }

    final punto = LatLng(widget.lat!, widget.lng!);
    final coordenadas =
        'Lat ${widget.lat!.toStringAsFixed(5)}, Lng ${widget.lng!.toStringAsFixed(5)}';

    if (_hayInternet == null) {
      return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
    }

    if (_hayInternet == false) {
      return _tarjeta(
        icono: Icons.gps_fixed,
        titulo: coordenadas,
        subtitulo: [
          if (texto.isNotEmpty) texto,
          'Mapa no disponible sin conexión',
        ].join('\n'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 220,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: punto,
                initialZoom: 14,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.itla.cielo_obs',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: punto,
                      width: 44,
                      height: 44,
                      child: Icon(Icons.location_on, size: 44, color: cs.error),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(coordenadas, style: Theme.of(context).textTheme.bodySmall),
        if (texto.isNotEmpty) Text(texto, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _tarjeta({required IconData icono, required String titulo, String? subtitulo}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icono),
        title: Text(titulo),
        subtitle: subtitulo != null ? Text(subtitulo) : null,
      ),
    );
  }
}
