// Angel Jefferson Sanchez Ventura
// Matricula: 2021-1816

import 'package:flutter/material.dart';

/// Constantes generales de la aplicación.
class AppConstants {
  AppConstants._();

  static const String appName = 'Observaciones del Cielo';
  static const String appVersion = '1.0.0';

  // Valores por defecto del perfil (se pueden editar desde "Acerca de").
  static const String nombreDefault = 'Ángel Jefferson';
  static const String apellidoDefault = 'Sánchez Ventura';
  static const String matriculaDefault = '2021-1816';
  static const String fraseDefault =
      'La curiosidad es el telescopio de la mente: quien observa el cielo '
      'con atención descubre que el universo siempre tiene algo nuevo que enseñar.';
  static const String fotoPerfilAsset = 'assets/images/foto_perfil.jpg';

  static const List<String> categorias = [
    'Fenómeno atmosférico',
    'Astronomía',
    'Aves',
    'Aeronave/Objeto artificial',
    'Otro',
  ];

  static const List<String> condicionesCielo = [
    'Despejado',
    'Parcialmente nublado',
    'Nublado',
    'Bruma',
    'Lluvia ligera',
    'Tormenta',
  ];

  static const List<String> unidadesDuracion = ['seg', 'min'];

  static IconData iconoCategoria(String categoria) {
    switch (categoria) {
      case 'Fenómeno atmosférico':
        return Icons.cloud;
      case 'Astronomía':
        return Icons.nightlight_round;
      case 'Aves':
        return Icons.flutter_dash;
      case 'Aeronave/Objeto artificial':
        return Icons.satellite_alt;
      default:
        return Icons.star;
    }
  }

  static IconData iconoCondicion(String condicion) {
    switch (condicion) {
      case 'Despejado':
        return Icons.wb_sunny;
      case 'Parcialmente nublado':
        return Icons.wb_cloudy;
      case 'Nublado':
        return Icons.cloud;
      case 'Bruma':
        return Icons.foggy;
      case 'Lluvia ligera':
        return Icons.water_drop;
      case 'Tormenta':
        return Icons.thunderstorm;
      default:
        return Icons.cloud_queue;
    }
  }
}