import 'package:flutter/material.dart';

class TarjetaEstado extends StatelessWidget {
  final String titulo;
  final String detalle;
  final IconData icono;
  final Color color;

  const TarjetaEstado({
    super.key,
    required this.titulo,
    required this.detalle,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icono, color: color),
        title: Text(titulo),
        subtitle: Text(detalle),
      ),
    );
  }
}
