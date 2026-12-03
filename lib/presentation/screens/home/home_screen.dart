import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/observacion.dart';
import '../../controllers/observaciones_controller.dart';
import '../../widgets/filtros_bar.dart';
import '../../widgets/observacion_card.dart';
import '../about/about_screen.dart';
import '../detail/observacion_detail_screen.dart';
import '../form/observacion_form_screen.dart';

/// Pantalla principal: listado de observaciones + filtros.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller, required this.onToggleTheme});

  final ObservacionesController controller;
  final void Function(Brightness actual) onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ObservacionesController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _c.cargar();
  }

  Future<void> _nueva() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ObservacionFormScreen(controller: _c)),
      );

  Future<void> _abrirDetalle(Observacion o) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ObservacionDetailScreen(controller: _c, observacion: o),
        ),
      );

  Future<bool> _confirmar({
    required String titulo,
    required String mensaje,
    required String accion,
  }) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(accion),
          ),
        ],
      ),
    );
    return r ?? false;
  }

  Future<void> _borrarTodo() async {
    final ok1 = await _confirmar(
      titulo: '¿Borrar todo?',
      mensaje: 'Se eliminarán TODAS las observaciones, fotos y notas de voz de este '
          'dispositivo. Esta acción no se puede deshacer.',
      accion: 'Continuar',
    );
    if (!ok1 || !mounted) return;
    final ok2 = await _confirmar(
      titulo: 'Confirmación final',
      mensaje: '¿Seguro que quieres dejar el equipo limpio?',
      accion: 'Borrar todo',
    );
    if (!ok2 || !mounted) return;
    await _c.borrarTodo();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Datos eliminados. El equipo quedó limpio.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final brillo = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.nightlight_round, color: cs.primary),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(AppConstants.appName, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: brillo == Brightness.dark ? 'Modo día' : 'Modo noche',
            onPressed: () => widget.onToggleTheme(brillo),
            icon: Icon(brillo == Brightness.dark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined),
          ),
          IconButton(
            tooltip: 'Acerca de',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(
            tooltip: 'Borrar Todo',
            onPressed: _borrarTodo,
            icon: Icon(Icons.delete_forever, color: cs.error),
          ),
        ],
      ),
      body: Column(
        children: [
          FiltrosBar(controller: _c),
          Expanded(
            child: ListenableBuilder(
              listenable: _c,
              builder: (context, _) {
                if (_c.cargando && _c.observaciones.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_c.observaciones.isEmpty) return _estadoVacio(context);
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                  itemCount: _c.observaciones.length,
                  itemBuilder: (_, i) {
                    final o = _c.observaciones[i];
                    return ObservacionCard(observacion: o, onTap: () => _abrirDetalle(o));
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nueva,
        icon: const Icon(Icons.add),
        label: const Text('Observar'),
      ),
    );
  }

  Widget _estadoVacio(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_border, size: 72, color: cs.primary),
            const SizedBox(height: 12),
            Text(
              _c.hayFiltros ? 'No hay observaciones con esos filtros' : 'Aún no hay observaciones',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _c.hayFiltros
                  ? 'Prueba limpiando los filtros.'
                  : 'Toca "Observar" para registrar lo que veas en el cielo.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
