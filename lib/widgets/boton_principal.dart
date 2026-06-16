import 'package:flutter/material.dart';

class BotonPrincipal extends StatelessWidget {
  final String etiqueta;
  final VoidCallback alPresionar;
  final bool esBotonSecundario;
  final bool estaDeshabilitado;
  final double? ancho;

  const BotonPrincipal({
    Key? key,
    required this.etiqueta,
    required this.alPresionar,
    this.esBotonSecundario = false,
    this.estaDeshabilitado = false,
    this.ancho,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (esBotonSecundario) {
      return SizedBox(
        width: ancho ?? double.infinity,
        child: OutlinedButton(
          onPressed: estaDeshabilitado ? null : alPresionar,
          child: Text(etiqueta),
        ),
      );
    }

    return SizedBox(
      width: ancho ?? double.infinity,
      child: ElevatedButton(
        onPressed: estaDeshabilitado ? null : alPresionar,
        child: Text(etiqueta),
      ),
    );
  }
}
