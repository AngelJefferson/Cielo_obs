import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'data/database/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fechas en español.
  await initializeDateFormatting('es');
  Intl.defaultLocale = 'es';

  // Abre (y crea si hace falta) la base de datos local antes de arrancar.
  await AppDatabase.instance.database;

  runApp(const CieloObsApp());
}
