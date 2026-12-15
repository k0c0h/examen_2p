import 'package:flutter/material.dart';

class CampoCodigo extends StatelessWidget {
  final String etiqueta;
  final TextEditingController controller;
  final bool oculto;
  final VoidCallback? alCambiarVisibilidad;

  const CampoCodigo({
    super.key,
    required this.etiqueta,
    required this.controller,
    this.oculto = true,
    this.alCambiarVisibilidad,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: oculto,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: alCambiarVisibilidad != null
            ? IconButton(
                icon: Icon(oculto ? Icons.visibility : Icons.visibility_off),
                onPressed: alCambiarVisibilidad,
              )
            : null,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
