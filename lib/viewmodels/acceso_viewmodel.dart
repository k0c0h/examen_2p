import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:local_auth/local_auth.dart';

import '../modelos/acceso_modelo.dart';

class AccesoViewModel extends ChangeNotifier {
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterLocalNotificationsPlugin _notificaciones =
      FlutterLocalNotificationsPlugin();

  final String codigoRegistrado = '1234';
  final int maxIntentos = 3;

  EstadoAutenticacion estado = EstadoAutenticacion.inicial;
  int intentosFallidos = 0;
  String _ultimoCodigo = '';
  bool codigoValidado = false;
  bool biometriaDisponible = false;
  bool biometriaFacialDisponible = false;
  bool biometriaValidada = false;
  bool notificacionEnviada = false;
  bool cargando = false;
  String mensajeEstado = 'Ingrese el código de acceso para iniciar sesión.';
  String? mensajeError;
  String metodoAcceso = 'Pendiente';
  DateTime? fechaAcceso;
  bool _notificacionesInicializadas = false;

  AccesoModelo get modelo => AccesoModelo(
        usuario: 'Usuario Autorizado',
        codigoIngresado: _ultimoCodigo,
        codigoValidado: codigoValidado,
        biometriaDisponible: biometriaDisponible,
        biometriaFacialDisponible: biometriaFacialDisponible,
        biometriaValidada: biometriaValidada,
        intentosFallidos: intentosFallidos,
        mensajeEtapa: mensajeEstado,
        metodoAcceso: metodoAcceso,
        fechaAcceso: fechaAcceso,
      );

  Future<void> inicializarNotificaciones() async {
    if (_notificacionesInicializadas) return;

    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _notificaciones.initialize(settings: settings);
      await _notificaciones
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _notificacionesInicializadas = true;
    } catch (_) {
      // Si el entorno no admite notificaciones nativas (por ejemplo, pruebas),
      // se mantiene la aplicación funcional sin detener el flujo.
    }
  }

  Future<void> mostrarNotificacionInicioSesion() async {
    await inicializarNotificaciones();

    const androidDetails = AndroidNotificationDetails(
      'canal_control_acceso',
      'Control de Acceso',
      channelDescription: 'Notificaciones de inicio de sesión seguro',
      importance: Importance.max,
      priority: Priority.high,
    );

    const darwinDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      await _notificaciones.show(
        id: 1,
        title: 'Control de acceso seguro',
        body: 'Inicio de sesión exitoso. Bienvenido a la aplicación',
        notificationDetails: details,
      );
      notificacionEnviada = true;
    } catch (_) {
      notificacionEnviada = false;
    }
  }

  Future<bool> iniciarSesion(String codigoIngresado) async {
    if (estado == EstadoAutenticacion.bloqueado) {
      mensajeError =
          'Acceso bloqueado por superar los $maxIntentos intentos fallidos.';
      notifyListeners();
      return false;
    }

    final codigo = codigoIngresado.trim();
    _ultimoCodigo = codigo;
    mensajeError = null;
    cargando = true;
    estado = EstadoAutenticacion.validandoCodigo;
    mensajeEstado = 'Etapa 1: Validando código de acceso...';
    notifyListeners();

    if (codigo.isEmpty) {
      cargando = false;
      estado = EstadoAutenticacion.error;
      mensajeError = 'Debe ingresar el código de acceso.';
      mensajeEstado = 'Etapa 1: Código de acceso vacío.';
      notifyListeners();
      return false;
    }

    if (codigo != codigoRegistrado) {
      _registrarIntentoFallido(
        mensaje: 'Código de acceso incorrecto.',
        etapa: 'Etapa 1: Código de acceso incorrecto.',
      );
      codigoValidado = false;
      biometriaValidada = false;
      cargando = false;
      notifyListeners();
      return false;
    }

    codigoValidado = true;
    estado = EstadoAutenticacion.solicitandoBiometria;
    mensajeEstado =
        'Etapa 2: Código validado. Verificando reconocimiento facial...';
    notifyListeners();

    final bool biometriaAprobada = await _validarBiometriaFacial();
    if (!biometriaAprobada) {
      cargando = false;
      notifyListeners();
      return false;
    }

    estado = EstadoAutenticacion.autenticado;
    intentosFallidos = 0;
    fechaAcceso = DateTime.now();
    mensajeError = null;
    mensajeEstado = 'Inicio de sesión exitoso. Bienvenido a la aplicación';

    await mostrarNotificacionInicioSesion();

    cargando = false;
    notifyListeners();
    return true;
  }

  Future<bool> _validarBiometriaFacial() async {
    try {
      final bool soportaBiometria = await _auth.canCheckBiometrics;
      final bool dispositivoSoportado = await _auth.isDeviceSupported();
      final List<BiometricType> disponibles =
          await _auth.getAvailableBiometrics();

      biometriaDisponible =
          (soportaBiometria || dispositivoSoportado) && disponibles.isNotEmpty;
      biometriaFacialDisponible = disponibles.contains(BiometricType.face);

      if (!biometriaDisponible) {
        biometriaValidada = false;
        metodoAcceso = 'Código de acceso (biometría facial no disponible)';
        mensajeEstado =
            'Etapa 2: El dispositivo no admite o no tiene habilitado el reconocimiento facial. Continuando acceso.';
        notifyListeners();
        return true;
      }

      mensajeEstado = biometriaFacialDisponible
          ? 'Etapa 2: Solicitando autenticación por reconocimiento facial...'
          : 'Etapa 2: Solicitando autenticación biométrica del dispositivo...';
      notifyListeners();

      final bool autenticado = await _auth.authenticate(
        localizedReason:
            'Confirme su identidad mediante reconocimiento facial para ingresar',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );

      if (autenticado) {
        biometriaValidada = true;
        metodoAcceso = biometriaFacialDisponible
            ? 'Código de acceso + Reconocimiento facial'
            : 'Código de acceso + Biometría del dispositivo';
        return true;
      }

      biometriaValidada = false;
      _registrarIntentoFallido(
        mensaje: 'Autenticación biométrica cancelada o no reconocida.',
        etapa: 'Etapa 2: Falló la verificación biométrica.',
      );
      return false;
    } on MissingPluginException {
      biometriaDisponible = false;
      biometriaFacialDisponible = false;
      biometriaValidada = false;
      metodoAcceso = 'Código de acceso (biometría no compatible en este entorno)';
      mensajeEstado =
          'Etapa 2: Reconocimiento facial no disponible en este dispositivo. Continuando acceso.';
      return true;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noBiometricHardware ||
          e.code == LocalAuthExceptionCode.noBiometricsEnrolled ||
          e.code == LocalAuthExceptionCode.noCredentialsSet) {
        biometriaDisponible = false;
        biometriaFacialDisponible = false;
        biometriaValidada = false;
        metodoAcceso = 'Código de acceso (biometría no configurada)';
        mensajeEstado =
            'Etapa 2: Biometría facial no disponible o sin registrar en el dispositivo. Continuando acceso.';
        return true;
      }

      biometriaValidada = false;
      _registrarIntentoFallido(
        mensaje: _mensajeErrorBiometria(e.code),
        etapa: 'Etapa 2: Error en autenticación biométrica.',
      );
      return false;
    } catch (_) {
      biometriaValidada = false;
      _registrarIntentoFallido(
        mensaje: 'No se pudo completar la autenticación biométrica.',
        etapa: 'Etapa 2: Error en autenticación biométrica.',
      );
      return false;
    }
  }

  String _mensajeErrorBiometria(LocalAuthExceptionCode code) {
    switch (code) {
      case LocalAuthExceptionCode.userCanceled:
        return 'Autenticación facial cancelada por el usuario.';
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return 'Biometría bloqueada temporalmente por demasiados intentos.';
      case LocalAuthExceptionCode.timeout:
        return 'Tiempo agotado para la verificación biométrica.';
      default:
        return 'Error al verificar el reconocimiento facial.';
    }
  }

  void _registrarIntentoFallido({
    required String mensaje,
    required String etapa,
  }) {
    intentosFallidos++;
    if (intentosFallidos >= maxIntentos) {
      estado = EstadoAutenticacion.bloqueado;
      mensajeError =
          '$mensaje Acceso bloqueado tras $intentosFallidos intentos fallidos.';
      mensajeEstado = 'Acceso bloqueado por seguridad.';
    } else {
      estado = EstadoAutenticacion.error;
      mensajeError = '$mensaje Intento $intentosFallidos de $maxIntentos.';
      mensajeEstado = etapa;
    }
  }

  void reiniciarIntentos() {
    intentosFallidos = 0;
    codigoValidado = false;
    biometriaValidada = false;
    estado = EstadoAutenticacion.inicial;
    mensajeError = null;
    mensajeEstado = 'Intentos reiniciados. Ingrese el código de acceso.';
    notifyListeners();
  }

  void cerrarSesion() {
    estado = EstadoAutenticacion.inicial;
    intentosFallidos = 0;
    _ultimoCodigo = '';
    codigoValidado = false;
    biometriaDisponible = false;
    biometriaFacialDisponible = false;
    biometriaValidada = false;
    notificacionEnviada = false;
    cargando = false;
    mensajeError = null;
    metodoAcceso = 'Pendiente';
    fechaAcceso = null;
    mensajeEstado = 'Sesión cerrada. Ingrese el código de acceso para entrar.';
    notifyListeners();
  }
}
