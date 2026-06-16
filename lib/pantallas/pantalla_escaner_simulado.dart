import 'package:flutter/material.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../servicios/servicio_inventario_simulado.dart';
import '../modelos/resultado_validacion.dart';
import '../tema/tema_aplicacion.dart';
import 'pantalla_detalle_bien.dart';

class PantallaEscanerSimulado extends StatefulWidget {
  const PantallaEscanerSimulado({Key? key}) : super(key: key);

  @override
  State<PantallaEscanerSimulado> createState() =>
      _PantallaEscanerSimuladoState();
}

class _PantallaEscanerSimuladoState extends State<PantallaEscanerSimulado> {
  final _servicioInventario = ServicioInventarioSimulado();
  String? _ultimoResultado;
  String? _tipoResultado; // 'exito', 'error', 'alerta', 'rechazado'

  void _procesarEscaneo(String codigoEscaneado) {
    // Paso 1: Sanitizar
    String codigoSanitizado = SanitizadorEntrada.normalizarCodigo(
      codigoEscaneado,
    );

    // Paso 2: Validar contra lista blanca
    ResultadoValidacion resultadoValidacion =
        ValidadoresSeguridad.validarCodigoBien(codigoSanitizado);

    if (!resultadoValidacion.esValido) {
      setState(() {
        _ultimoResultado = resultadoValidacion.mensaje;
        _tipoResultado = 'rechazado';
      });
      return;
    }

    // Paso 3: Buscar en inventario
    var bien = _servicioInventario.buscarPorCodigo(codigoSanitizado);

    if (bien == null) {
      setState(() {
        _ultimoResultado = 'Código no encontrado en el inventario.';
        _tipoResultado = 'error';
      });
      return;
    }

    // Paso 4: Verificar si ya fue revisado
    if (bien.estadoRevision.toString().contains('revisado')) {
      setState(() {
        _ultimoResultado = 'Este bien ya fue revisado anteriormente.';
        _tipoResultado = 'alerta';
      });
      return;
    }

    // Bien encontrado y pendiente
    setState(() {
      _ultimoResultado = 'Bien encontrado: ${bien.nombre}';
      _tipoResultado = 'exito';
    });

    // Navegar al detalle del bien
    Future.delayed(Duration(milliseconds: 300)).then((_) {
      if (mounted) {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (_) => PantallaDetalleBien(bien: bien),
              ),
            )
            .then((_) {
              // Limpiar mensaje al volver
              setState(() {
                _ultimoResultado = null;
              });
            });
      }
    });
  }

  Widget _construirBotonEscaneo(
    String etiqueta,
    String codigoEscaneo,
    IconData icono,
  ) {
    return ElevatedButton.icon(
      onPressed: () => _procesarEscaneo(codigoEscaneo),
      icon: Icon(icono),
      label: Text(etiqueta),
      style: ElevatedButton.styleFrom(
        backgroundColor: TemaAplicacion.verdePrincipal,
        padding: EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Color _obtenerColorResultado() {
    switch (_tipoResultado) {
      case 'exito':
        return Colors.green;
      case 'error':
        return TemaAplicacion.rojo;
      case 'alerta':
        return TemaAplicacion.dorado;
      case 'rechazado':
        return TemaAplicacion.rojo;
      default:
        return TemaAplicacion.textoSecundario;
    }
  }

  IconData _obtenerIconoResultado() {
    switch (_tipoResultado) {
      case 'exito':
        return Icons.check_circle;
      case 'error':
        return Icons.error_outline;
      case 'alerta':
        return Icons.warning_amber;
      case 'rechazado':
        return Icons.security;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Escaneo Simulado')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Instrucciones
              Card(
                color: TemaAplicacion.fondoClaro,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Haga clic en un botón para simular el escaneo de un código de barras. Los botones incluyen casos válidos, inválidos y de ataque.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Resultado del último escaneo
              if (_ultimoResultado != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _obtenerColorResultado().withOpacity(0.1),
                      border: Border.all(color: _obtenerColorResultado()),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _obtenerIconoResultado(),
                          color: _obtenerColorResultado(),
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _ultimoResultado!,
                            style: TextStyle(
                              color: _obtenerColorResultado(),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Botones de escaneo - Casos válidos
              Text(
                '✓ Escaneos Válidos',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  'BIE-001',
                  'BIE-001',
                  Icons.qr_code_2,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  'LAP-100',
                  'LAP-100',
                  Icons.qr_code_2,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  'MON-200',
                  'MON-200',
                  Icons.qr_code_2,
                ),
              ),
              SizedBox(height: 20),

              // Botones de escaneo - Casos inválidos
              Text(
                '✗ Escaneos Inválidos (Validación)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  'Código no existente',
                  'XXX-999',
                  Icons.qr_code_2,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  'Caracteres inválidos',
                  '###@@@',
                  Icons.qr_code_2,
                ),
              ),
              SizedBox(height: 20),

              // Botones de escaneo - Intentos de ataque
              Text(
                '🔒 Intentos de Ataque (Bloqueados)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  "SQL Injection: ' OR '1'='1",
                  "' OR '1'='1",
                  Icons.security_outlined,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  "SQL: DROP TABLE bienes",
                  "'; DROP TABLE bienes;--",
                  Icons.security_outlined,
                ),
              ),
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _construirBotonEscaneo(
                  "XSS: alert('xss')",
                  "alert('xss')",
                  Icons.security_outlined,
                ),
              ),
              SizedBox(height: 20),

              // Información de seguridad
              Card(
                color: Color(0xFFaa3bff).withOpacity(0.1),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Protecciones Implementadas:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Lista blanca: Solo se aceptan [A-Z0-9-]{3,20}\n'
                        '• Sanitización: trim() y toUpperCase()\n'
                        '• Rechazo de caracteres peligrosos\n'
                        '• Validación aplicada antes de procesar',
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
}
