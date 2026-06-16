import 'package:flutter/material.dart';
import 'tema/tema_aplicacion.dart';
import 'pantallas/pantalla_login.dart';

void main() {
  runApp(const AplicacionInventario());
}

class AplicacionInventario extends StatelessWidget {
  const AplicacionInventario({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Gestión de Inventario - Módulo Móvil',
      theme: TemaAplicacion.crearTema(),
      home: const PantallaLogin(),
      debugShowCheckedModeBanner: false,
    );
  }
}
