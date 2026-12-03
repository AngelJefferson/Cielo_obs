// Angel Jefferson Sanchez Ventura
// Matricula: 2021-1816

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../controllers/observaciones_controller.dart';

/// Barra de filtros: fecha (rango), categoría y lugar.
class FiltrosBar extends StatefulWidget {
  const FiltrosBar({super.key, required this.controller});

  final ObservacionesController controller;

  @override
  State<FiltrosBar> createState() => _FiltrosBarState();
}

class _FiltrosBarState extends State<FiltrosBar> {
  final TextEditingController _lugarCtrl = TextEditingController();

  @override
  void dispose() {
    _lugarCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFechas() async {
    final c = widget.controller;
    final ahora = DateTime.now();
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: ahora.add(const Duration(days: 1)),
      initialDateRange: (c.desde != null && c.hasta != null)
          ? DateTimeRange(start: c.desde!, end: c.hasta!)
          : null,
      helpText: 'Filtrar por fecha',
    );
    if (rango != null) await c.setRangoFechas(rango);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final etiquetaFecha = (c.desde != null && c.hasta != null)
            ? '${FechaUtils.formatearFecha(c.desde!)} - ${FechaUtils.formatearFecha(c.hasta!)}'
            : 'Fecha';
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Column(
            children: [
              TextField(
                controller: _lugarCtrl,
                onChanged: c.setLugar,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.place_outlined),
                  hintText: 'Filtrar por lugar (sector, municipio, provincia)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _elegirFechas,
                      icon: const Icon(Icons.calendar_month, size: 18),
                      label: Text(etiquetaFecha, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      key: ValueKey(c.categoria),
                      initialValue: c.categoria,
                      isExpanded: true,
                      decoration: InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Todas')),
                        ...AppConstants.categorias.map(
                          (e) => DropdownMenuItem<String?>(
                            value: e,
                            child: Text(e, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: c.setCategoria,
                    ),
                  ),
                ],
              ),
              if (c.hayFiltros)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      _lugarCtrl.clear();
                      c.limpiarFiltros();
                    },
                    icon: const Icon(Icons.filter_alt_off, size: 18),
                    label: const Text('Limpiar filtros'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}