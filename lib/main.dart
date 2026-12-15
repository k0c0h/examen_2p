import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/acceso_viewmodel.dart';
import 'vistas/pantallas/acceso_pantalla.dart';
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
      title: 'Control de Acceso Seguro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AccesoPantalla(),
        '/principal': (context) => const PrincipalPantalla(),
      },
    );
  }
}
