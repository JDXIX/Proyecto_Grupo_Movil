import 'package:flutter/material.dart';

class CampoSeguro extends StatefulWidget {
  final String etiqueta;
  final String? textoAyuda;
  final bool esContrasena;
  final bool estaDeshabilitado;
  final TextEditingController? controlador;
  final Function(String)? alCambiar;
  final String? Function(String?)? validador;
  final TextInputType tipoEntrada;

  const CampoSeguro({
    super.key,
    required this.etiqueta,
    this.textoAyuda,
    this.esContrasena = false,
    this.estaDeshabilitado = false,
    this.controlador,
    this.alCambiar,
    this.validador,
    this.tipoEntrada = TextInputType.text,
  });

  @override
  State<CampoSeguro> createState() => _CampoSeguroState();
}

class _CampoSeguroState extends State<CampoSeguro> {
  late bool _mostrarContrasena;

  @override
  void initState() {
    super.initState();
    _mostrarContrasena = false;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      onChanged: widget.alCambiar,
      validator: widget.validador,
      enabled: !widget.estaDeshabilitado,
      obscureText: widget.esContrasena && !_mostrarContrasena,
      keyboardType: widget.tipoEntrada,
      decoration: InputDecoration(
        labelText: widget.etiqueta,
        helperText: widget.textoAyuda,
        suffixIcon: widget.esContrasena
            ? IconButton(
                icon: Icon(
                  _mostrarContrasena ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _mostrarContrasena = !_mostrarContrasena;
                  });
                },
              )
            : null,
      ),
    );
  }
}
