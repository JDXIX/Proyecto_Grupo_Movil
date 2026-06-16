import 'package:flutter/material.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../servicios/servicio_inventario_simulado.dart';
import '../modelos/resultado_validacion.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';
import 'pantalla_detalle_bien.dart';

class PantallaBuscarBien extends StatefulWidget {
  const PantallaBuscarBien({Key? key}) : super(key: key);

  @override
  State<PantallaBuscarBien> createState() => _PantallaBuscarBienState();
}

class _PantallaBuscarBienState extends State<PantallaBuscarBien> {
  final _controladorCodigo = TextEditingController();
  final _servicioInventario = ServicioInventarioSimulado();
  String? _mensajeResultado;
  bool _resultadoPositivo = false;

  @override
  void dispose() {
    _controladorCodigo.dispose();
    super.dispose();
  }

  void _buscarBien() {
    String codigoIngresado = _controladorCodigo.text;

    // Paso 1: Sanitizar la entrada
    String codigoSanitizado = SanitizadorEntrada.normalizarCodigo(
      codigoIngresado,
    );

    // Paso 2: Validar contra lista blanca
    ResultadoValidacion resultadoValidacion =
        ValidadoresSeguridad.validarCodigoBien(codigoSanitizado);

    if (!resultadoValidacion.esValido) {
      setState(() {
        _mensajeResultado = resultadoValidacion.mensaje;
        _resultadoPositivo = false;
      });
      return;
    }

    // Paso 3: Buscar en inventario
    var bien = _servicioInventario.buscarPorCodigo(codigoSanitizado);

    if (bien == null) {
      setState(() {
        _mensajeResultado = ValidadoresSeguridad.obtenerMensajeSeguro(
          'bienNoEncontrado',
        );
        _resultadoPositivo = false;
      });
      return;
    }

    // Bien encontrado
    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (_) => PantallaDetalleBien(bien: bien)),
        )
        .then((valor) {
          // Refrescar después de volver de la pantalla de detalle
          setState(() {
            _controladorCodigo.clear();
            _mensajeResultado = null;
          });
        });
  }

  void _limpiarBusqueda() {
    setState(() {
      _controladorCodigo.clear();
      _mensajeResultado = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Buscar Bien')),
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
                    'Ingrese el código del bien para buscarlo en el inventario. Solo se aceptan letras, números y guion.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Campo de búsqueda
              Text(
                'Código del Bien',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8),
              CampoSeguro(
                etiqueta: 'Ej: BIE-001',
                controlador: _controladorCodigo,
                textoAyuda: 'Formato: XXX-### (3-20 caracteres)',
              ),
              SizedBox(height: 20),

              // Resultado del mensaje
              if (_mensajeResultado != null)
                Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _resultadoPositivo
                          ? Colors.green.withOpacity(0.1)
                          : TemaAplicacion.rojo.withOpacity(0.1),
                      border: Border.all(
                        color: _resultadoPositivo
                            ? Colors.green
                            : TemaAplicacion.rojo,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _resultadoPositivo
                              ? Icons.check_circle
                              : Icons.error_outline,
                          color: _resultadoPositivo
                              ? Colors.green
                              : TemaAplicacion.rojo,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _mensajeResultado!,
                            style: TextStyle(
                              color: _resultadoPositivo
                                  ? Colors.green
                                  : TemaAplicacion.rojo,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Botones
              BotonPrincipal(etiqueta: '🔍 Buscar', alPresionar: _buscarBien),
              SizedBox(height: 12),
              BotonPrincipal(
                etiqueta: 'Limpiar',
                alPresionar: _limpiarBusqueda,
                esBotonSecundario: true,
              ),
              SizedBox(height: 32),

              // Ejemplos de códigos válidos e inválidos
              Text('Ejemplos', style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: 12),
              Card(
                color: Colors.green.withOpacity(0.05),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Válidos:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'BIE-001, LAP-100, MON-200, IMP-300',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              Card(
                color: TemaAplicacion.rojo.withOpacity(0.05),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rechazados (Validación por lista blanca):',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "' OR '1'='1 (SQL Injection)\nalert('xss') (XSS)\n###@@@ (caracteres inválidos)",
                        style: TextStyle(fontSize: 12),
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
