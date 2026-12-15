import 'package:flutter/material.dart';

class CampoCodigo extends StatelessWidget {
  final String etiqueta;
  final TextEditingController controller;
  final bool oculto;
  final VoidCallback alCambiarVisibilidad;

  const CampoCodigo({
    super.key,
    required this.etiqueta,
    required this.controller,
    required this.oculto,
    required this.alCambiarVisibilidad,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: oculto,
      decoration: InputDecoration(
        labelText: etiqueta,
        filled: true,
        fillColor: const Color(0xFFF7F9FD),
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          icon: Icon(
            oculto ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: alCambiarVisibilidad,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}
