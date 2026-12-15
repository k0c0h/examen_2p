import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../modelos/acceso_modelo.dart';
import '../../viewmodels/acceso_viewmodel.dart';
import '../widgets/campo_codigo.dart';
import '../widgets/tarjeta_estado.dart';

class AccesoPantalla extends StatefulWidget {
  const AccesoPantalla({super.key});

  @override
  State<AccesoPantalla> createState() => _AccesoPantallaState();
}

class _AccesoPantallaState extends State<AccesoPantalla> {
  final codigoController = TextEditingController();
  bool ocultarCodigo = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AccesoViewModel>().inicializarNotificaciones();
    });
  }

  @override
  void dispose() {
    codigoController.dispose();
    super.dispose();
  }

  Future<void> validarAcceso() async {
    final vm = context.read<AccesoViewModel>();
    final ok = await vm.iniciarSesion(codigoController.text);

    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inicio de sesión exitoso. Bienvenido a la aplicación'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pushReplacementNamed(context, '/principal');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.mensajeError ?? 'No se pudo iniciar sesión.'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AccesoViewModel>();
    final bool bloqueado = vm.estado == EstadoAutenticacion.bloqueado;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Acceso Seguro'),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.security,
              size: 64,
              color: Colors.blue,
            ),
            const SizedBox(height: 10),
            const Text(
              'Inicio de sesión',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Código registrado: ${vm.codigoRegistrado}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            CampoCodigo(
              etiqueta: 'Código de acceso',
              controller: codigoController,
              oculto: ocultarCodigo,
              alCambiarVisibilidad: () {
                setState(() {
                  ocultarCodigo = !ocultarCodigo;
                });
              },
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: vm.cargando || bloqueado ? null : validarAcceso,
              child: vm.cargando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Validar e ingresar'),
            ),
            if (bloqueado) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  codigoController.clear();
                  vm.reiniciarIntentos();
                },
                child: const Text('Reiniciar intentos'),
              ),
            ],
            const SizedBox(height: 15),
            Card(
              color: vm.mensajeError != null
                  ? Colors.red.shade50
                  : Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vm.mensajeEstado,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (vm.mensajeError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        vm.mensajeError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      'Intentos fallidos: ${vm.intentosFallidos} / ${vm.maxIntentos}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Estado de cada etapa',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TarjetaEstado(
              titulo: '1. Código de acceso',
              detalle: vm.codigoValidado
                  ? 'Código validado correctamente'
                  : (vm.estado == EstadoAutenticacion.error || bloqueado
                      ? 'Código incorrecto o pendiente'
                      : 'Pendiente de validación'),
              icono: vm.codigoValidado
                  ? Icons.check_circle
                  : (vm.estado == EstadoAutenticacion.error || bloqueado
                      ? Icons.error
                      : Icons.password),
              color: vm.codigoValidado
                  ? Colors.green
                  : (vm.estado == EstadoAutenticacion.error || bloqueado
                      ? Colors.red
                      : Colors.grey),
            ),
            TarjetaEstado(
              titulo: '2. Reconocimiento facial',
              detalle: vm.biometriaValidada
                  ? 'Autenticación biométrica aprobada'
                  : (vm.estado == EstadoAutenticacion.solicitandoBiometria
                      ? 'Esperando verificación facial...'
                      : 'Se solicita después de validar el código'),
              icono: vm.biometriaValidada ? Icons.face : Icons.face_retouching_natural,
              color: vm.biometriaValidada
                  ? Colors.green
                  : (vm.estado == EstadoAutenticacion.solicitandoBiometria
                      ? Colors.blue
                      : Colors.grey),
            ),
            TarjetaEstado(
              titulo: '3. Notificación y acceso',
              detalle: vm.notificacionEnviada
                  ? 'Notificación enviada e ingreso habilitado'
                  : 'Pendiente de completar la autenticación',
              icono: vm.notificacionEnviada
                  ? Icons.notifications_active
                  : Icons.notifications_none,
              color: vm.notificacionEnviada ? Colors.green : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
