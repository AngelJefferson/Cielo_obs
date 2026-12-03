import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'presentation/controllers/observaciones_controller.dart';
import 'presentation/screens/home/home_screen.dart';

/// Raíz de la aplicación: tema, idioma y pantalla inicial.
class CieloObsApp extends StatefulWidget {
  const CieloObsApp({super.key});

  @override
  State<CieloObsApp> createState() => _CieloObsAppState();
}

class _CieloObsAppState extends State<CieloObsApp> {
  final ObservacionesController _controller = ObservacionesController();
  ThemeMode _modo = ThemeMode.dark; // tema noche por defecto

  void _alternarTema(Brightness actual) {
    setState(() {
      _modo = actual == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dia,
      darkTheme: AppTheme.noche,
      themeMode: _modo,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(controller: _controller, onToggleTheme: _alternarTema),
    );
  }
}
