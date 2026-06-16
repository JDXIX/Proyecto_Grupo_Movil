import 'package:flutter/material.dart';
import '../modelos/bien.dart';
import '../servicios/servicio_inventario_simulado.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';

class PantallaDetalleBien extends StatefulWidget {
  final Bien bien;

  const PantallaDetalleBien({Key? key, required this.bien}) : super(key: key);

  @override
  State<PantallaDetalleBien> createState() => _PantallaDetalleBienState();
}

class _PantallaDetalleBienState extends State<PantallaDetalleBien> {
  final _servicioInventario = ServicioInventarioSimulado();
  late Bien _bienActualizado;
  String? _mensajeRevision;
  bool _esRevisionPositiva = false;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _bienActualizado = widget.bien;
  }

  void _registrarRevision() async {
    setState(() {
      _cargando = true;
    });

    // Pausa para simular procesamiento
    await Future.delayed(Duration(milliseconds: 500));

    String resultado = _servicioInventario.registrarRevision(
      _bienActualizado.codigo,
    );

    if (!mounted) return;

    setState(() {
      _cargando = false;
      _mensajeRevision = resultado;
      _esRevisionPositiva =
          _bienActualizado.estadoRevision == EstadoRevision.revisado &&
          resultado.contains('exitosamente');
      _bienActualizado = widget.bien; // Actualizar referencia
    });
  }

  @override
  Widget build(BuildContext context) {
    bool estaRevisado =
        _bienActualizado.estadoRevision == EstadoRevision.revisado;

    return Scaffold(
      appBar: AppBar(title: Text('Detalle del Bien')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Estado del bien
              Card(
                color: estaRevisado
                    ? Colors.green.withOpacity(0.1)
                    : TemaAplicacion.dorado.withOpacity(0.1),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        estaRevisado
                            ? Icons.check_circle
                            : Icons.pending_actions,
                        color: estaRevisado
                            ? Colors.green
                            : TemaAplicacion.dorado,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estado de Revisión',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            _bienActualizado.obtenerEstadoFormato(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: estaRevisado
                                      ? Colors.green
                                      : TemaAplicacion.dorado,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Información del bien
              _construirFila(context, 'Código:', _bienActualizado.codigo),
              _construirFila(
                context,
                'Código de Barras:',
                _bienActualizado.codigoBarras,
              ),
              _construirFila(context, 'Nombre:', _bienActualizado.nombre),
              SizedBox(height: 12),

              Text(
                'Descripción:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              SizedBox(height: 4),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    _bienActualizado.descripcion,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              SizedBox(height: 16),

              _construirFila(
                context,
                'Responsable:',
                _bienActualizado.responsable,
              ),
              _construirFila(context, 'Ubicación:', _bienActualizado.ubicacion),
              SizedBox(height: 12),

              Text(
                'Observación de Seguridad:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              SizedBox(height: 4),
              Card(
                color: TemaAplicacion.fondoCodigo,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    _bienActualizado.observacionSeguridad,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Mensaje de resultado
              if (_mensajeRevision != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _esRevisionPositiva
                          ? Colors.green.withOpacity(0.1)
                          : TemaAplicacion.dorado.withOpacity(0.1),
                      border: Border.all(
                        color: _esRevisionPositiva
                            ? Colors.green
                            : TemaAplicacion.dorado,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _esRevisionPositiva
                              ? Icons.check_circle
                              : Icons.info_outline,
                          color: _esRevisionPositiva
                              ? Colors.green
                              : TemaAplicacion.dorado,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _mensajeRevision!,
                            style: TextStyle(
                              color: _esRevisionPositiva
                                  ? Colors.green
                                  : TemaAplicacion.dorado,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Botón Registrar Revisión
              if (!estaRevisado)
                BotonPrincipal(
                  etiqueta: _cargando
                      ? 'Registrando...'
                      : '✓ Registrar Revisión',
                  alPresionar: _registrarRevision,
                  estaDeshabilitado: _cargando,
                )
              else
                Card(
                  color: Colors.green.withOpacity(0.1),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: Text(
                        'Este bien ya ha sido revisado.',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

              SizedBox(height: 20),

              // Información académica
              Card(
                color: Color(0xFFaa3bff).withOpacity(0.1),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Seguridad Implementada:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Fallo seguro: Un bien revisado no puede registrarse nuevamente.\n'
                        '• Control de duplicados: La lógica está centralizada en el servicio.\n'
                        '• Mensajes controlados: No se expone información interna del sistema.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFila(BuildContext context, String etiqueta, String valor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              etiqueta,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(valor, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
