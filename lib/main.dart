import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/acceso_viewmodel.dart';
import 'vistas/pantallas/acceso_pantalla.dart';
import 'vistas/pantallas/facial_pantalla.dart';
import 'vistas/pantallas/principal_pantalla.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AccesoViewModel(),
      child: const MiApp(),
    ),
  );
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Control de Acceso',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1E3A8A),
        scaffoldBackgroundColor: const Color(0xFFF3F6FC),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AccesoPantalla(),
        '/facial': (context) => const FacialPantalla(),
        '/principal': (context) => const PrincipalPantalla(),
      },
    );
  }
}
