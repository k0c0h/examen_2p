import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../modelos/acceso_modelo.dart';

class AccesoViewModel extends ChangeNotifier {
  final FlutterLocalNotificationsPlugin _notificaciones =
      FlutterLocalNotificationsPlugin();

  final String codigoRegistrado = '1234';
  final int maxIntentos = 3;

  int intentosFallidos = 0;
  bool codigoValidado = false;
  bool rostroVerificado = false;
  bool autenticado = false;
  String? mensajeError;
  bool _notificacionesListas = false;

  bool get bloqueado => intentosFallidos >= maxIntentos;

  AccesoModelo get modelo => AccesoModelo(
        usuario: 'Usuario Autorizado',
        codigoValidado: codigoValidado,
        rostroVerificado: rostroVerificado,
        intentosFallidos: intentosFallidos,
      );

  Future<void> inicializarNotificaciones() async {
    if (_notificacionesListas) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _notificaciones.initialize(
        settings: const InitializationSettings(android: android),
      );
      await _notificaciones
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _notificacionesListas = true;
    } catch (_) {}
  }

  Future<void> _enviarNotificacion() async {
    await inicializarNotificaciones();
    const androidDetails = AndroidNotificationDetails(
      'canal_acceso',
      'Control de Acceso',
      importance: Importance.max,
      priority: Priority.high,
    );
    try {
      await _notificaciones.show(
        id: 1,
        title: 'Control de Acceso',
        body: 'Inicio de sesión exitoso. Bienvenido a la aplicación',
        notificationDetails: const NotificationDetails(android: androidDetails),
      );
    } catch (_) {}
  }

  bool validarCodigo(String codigo) {
    if (bloqueado) {
      mensajeError = 'Acceso bloqueado por intentos fallidos.';
      notifyListeners();
      return false;
    }

    if (codigo.trim().isEmpty) {
      mensajeError = 'Ingresa el código de acceso.';
      notifyListeners();
      return false;
    }

    if (codigo.trim() != codigoRegistrado) {
      registrarError('Código incorrecto.');
      return false;
    }

    codigoValidado = true;
    mensajeError = null;
    notifyListeners();
    return true;
  }

  Future<void> completarAcceso({bool conRostro = true}) async {
    rostroVerificado = conRostro;
    autenticado = true;
    intentosFallidos = 0;
    mensajeError = null;
    await _enviarNotificacion();
    notifyListeners();
  }

  void registrarError(String detalle) {
    intentosFallidos++;
    codigoValidado = false;
    rostroVerificado = false;
    mensajeError = bloqueado
        ? '$detalle Acceso bloqueado ($intentosFallidos/$maxIntentos).'
        : '$detalle Intento $intentosFallidos de $maxIntentos.';
    notifyListeners();
  }

  void reiniciarIntentos() {
    intentosFallidos = 0;
    mensajeError = null;
    notifyListeners();
  }

  void cerrarSesion() {
    intentosFallidos = 0;
    codigoValidado = false;
    rostroVerificado = false;
    autenticado = false;
    mensajeError = null;
    notifyListeners();
  }
}
