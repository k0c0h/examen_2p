class AccesoModelo {
  final String usuario;
  final bool codigoValidado;
  final bool rostroVerificado;
  final int intentosFallidos;

  AccesoModelo({
    required this.usuario,
    required this.codigoValidado,
    required this.rostroVerificado,
    required this.intentosFallidos,
  });
}
