import 'package:flutter/material.dart';
import '../tema/tema_aplicacion.dart';

class TarjetaSeguridad extends StatelessWidget {
  final String titulo;
  final String contenido;
  final IconData icono;
  final Color? colorFondo;

  const TarjetaSeguridad({
    Key? key,
    required this.titulo,
    required this.contenido,
    required this.icono,
    this.colorFondo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colorFondo ?? TemaAplicacion.blanco,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: TemaAplicacion.accentoMorado, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(contenido, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
