// Angel Jefferson Sanchez Ventura
// Matricula: 2021-1816

import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/media_service.dart';
import '../../../data/models/perfil.dart';
import '../../../data/repositories/perfil_repository.dart';

/// "Acerca de": información del observador que usa la app.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final PerfilRepository _repo = PerfilRepository();
  Perfil? _perfil;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final p = await _repo.obtener();
    if (!mounted) return;

    if (p.matricula.trim().isEmpty ||
        p.matricula == 'TU_MATRICULA' ||
        p.nombre.trim().isEmpty) {
      final inicial = p.copyWith(
        nombre: AppConstants.nombreDefault,
        apellido: AppConstants.apellidoDefault,
        matricula: AppConstants.matriculaDefault,
        frase: p.frase.trim().isEmpty ? AppConstants.fraseDefault : p.frase,
      );
      await _repo.guardar(inicial);
      if (mounted) setState(() => _perfil = inicial);
    } else {
      setState(() => _perfil = p);
    }
  }

  ImageProvider _imagen(String ruta) {
    if (ruta.isEmpty || ruta.startsWith('assets/')) {
      return AssetImage(ruta.isEmpty ? AppConstants.fotoPerfilAsset : ruta);
    }
    final f = File(ruta);
    if (f.existsSync()) {
      return FileImage(f);
    }
    return const AssetImage(AppConstants.fotoPerfilAsset);
  }

  Future<void> _cambiarFoto() async {
    final ruta = await MediaService.elegirFotoPerfil();
    if (ruta == null || _perfil == null) return;
    final nuevo = _perfil!.copyWith(fotoPath: ruta);
    await _repo.guardar(nuevo);
    if (mounted) setState(() => _perfil = nuevo);
  }

  Future<void> _editar() async {
    final p = _perfil;
    if (p == null) return;

    final formKey = GlobalKey<FormState>();
    final nombre = TextEditingController(text: p.nombre);
    final apellido = TextEditingController(text: p.apellido);
    final matricula = TextEditingController(text: p.matricula);
    final frase = TextEditingController(text: p.frase);

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar perfil'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nombre,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa tu nombre' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: apellido,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Apellido'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa tu apellido' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: matricula,
                  decoration: const InputDecoration(labelText: 'Matrícula'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa tu matrícula' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: frase,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Frase motivadora'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingresa una frase' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (guardar == true) {
      final nuevo = p.copyWith(
        nombre: nombre.text.trim(),
        apellido: apellido.text.trim(),
        matricula: matricula.text.trim(),
        frase: frase.text.trim(),
      );
      await _repo.guardar(nuevo);
      if (mounted) setState(() => _perfil = nuevo);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      nombre.dispose();
      apellido.dispose();
      matricula.dispose();
      frase.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = _perfil;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Acerca de'),
        actions: [
          if (p != null)
            IconButton(
              tooltip: 'Editar perfil',
              onPressed: _editar,
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
      body: p == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 72,
                        backgroundColor: cs.primary,
                        child: CircleAvatar(
                          radius: 68,
                          backgroundImage: _imagen(p.fotoPath),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: IconButton.filled(
                          tooltip: 'Cambiar foto',
                          onPressed: _cambiarFoto,
                          icon: const Icon(Icons.photo_camera, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  p.nombreCompleto,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.badge, size: 18),
                        label: Text('Matrícula: ${p.matricula}'),
                      ),
                      const Chip(
                        avatar: Icon(Icons.school, size: 18),
                        label: Text('Desarrollo de Software · ITLA'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.format_quote, size: 32, color: cs.primary),
                        const SizedBox(height: 8),
                        Text(
                          p.frase,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontStyle: FontStyle.italic, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.nightlight_round, color: cs.primary),
                      const SizedBox(height: 4),
                      const Text(AppConstants.appName),
                      Text(
                        'Versión ${AppConstants.appVersion} · Funciona sin internet',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}