enum EstadoAutenticacion {
  inicial,
  validandoCodigo,
  solicitandoBiometria,
  autenticado,
  error,
  bloqueado,
}

class AccesoModelo {
  final String usuario;
  final String codigoIngresado;
  final bool codigoValidado;
  final bool biometriaDisponible;
  final bool biometriaFacialDisponible;
  final bool biometriaValidada;
  final int intentosFallidos;
  final String mensajeEtapa;
  final String metodoAcceso;
  final DateTime? fechaAcceso;

  AccesoModelo({
    required this.usuario,
    required this.codigoIngresado,
    required this.codigoValidado,
    required this.biometriaDisponible,
    required this.biometriaFacialDisponible,
    required this.biometriaValidada,
    required this.intentosFallidos,
    required this.mensajeEtapa,
    required this.metodoAcceso,
    this.fechaAcceso,
  });
}
