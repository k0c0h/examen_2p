import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/acceso_viewmodel.dart';

class PrincipalPantalla extends StatelessWidget {
  const PrincipalPantalla({super.key});

  Widget dato(String titulo, String valor) {
    return ListTile(
      title: Text(titulo),
      subtitle: Text(valor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AccesoViewModel>();
    final acceso = vm.modelo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pantalla Principal'),
        centerTitle: true,
        elevation: 2,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.verified_user,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 10),
            const Text(
              'Inicio de sesión exitoso. Bienvenido a la aplicación',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  dato('Usuario', acceso.usuario),
                  dato(
                    'Validación de código',
                    acceso.codigoValidado ? 'Validado' : 'No validado',
                  ),
                  dato(
                    'Reconocimiento facial',
                    acceso.biometriaValidada
                        ? 'Verificado'
                        : 'No disponible / omitido por el dispositivo',
                  ),
                  dato('Método de acceso', acceso.metodoAcceso),
                  dato(
                    'Notificación local',
                    vm.notificacionEnviada
                        ? 'Enviada correctamente'
                        : 'No disponible en este entorno',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                vm.cerrarSesion();
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sesión cerrada correctamente'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
                Navigator.pushReplacementNamed(context, '/');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
