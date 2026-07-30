import 'package:flutter/material.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';

class PantallaResumenRevision extends StatelessWidget {
  final String estadoFinal;
  final int faltantes;
  final DateTime fecha;

  const PantallaResumenRevision({
    Key? key,
    required this.estadoFinal,
    required this.faltantes,
    required this.fecha,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final completada = estadoFinal == 'Completada';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen de Auditoría'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                completada
                    ? Icons.check_circle_outline
                    : Icons.warning_amber_outlined,
                size: 88,
                color: completada ? Colors.green : TemaAplicacion.dorado,
              ),
              const SizedBox(height: 24),
              Text(
                'Auditoría Finalizada',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'La sesión ha sido clausurada con éxito.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: TemaAplicacion.textoSecundario,
                ),
                textAlign: TextAlign.center,
              ),
              const Divider(height: 48),

              // Detail box
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _construirFilaResumen(
                        context,
                        'Estado de Cobertura:',
                        estadoFinal,
                        completada ? Colors.green : TemaAplicacion.dorado,
                      ),
                      const SizedBox(height: 12),
                      _construirFilaResumen(
                        context,
                        'Bienes Faltantes:',
                        faltantes.toString(),
                        faltantes > 0 ? TemaAplicacion.rojo : Colors.green,
                      ),
                      const SizedBox(height: 12),
                      _construirFilaResumen(
                        context,
                        'Fecha Clausura:',
                        '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}',
                        TemaAplicacion.tituloTextoFuerte,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              BotonPrincipal(
                etiqueta: '🏠 Volver al Menú Principal',
                alPresionar: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFilaResumen(
    BuildContext context,
    String etiqueta,
    String valor,
    Color valorColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          etiqueta,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: TemaAplicacion.textoSecundario,
          ),
        ),
        Text(
          valor,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: valorColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
