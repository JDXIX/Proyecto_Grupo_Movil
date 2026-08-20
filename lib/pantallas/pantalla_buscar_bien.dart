import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../servicios/servicio_elementos_api.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';
import 'pantalla_detalle_bien.dart';
import 'pantalla_escaner.dart';

class PantallaBuscarBien extends StatefulWidget {
  const PantallaBuscarBien({Key? key}) : super(key: key);

  @override
  State<PantallaBuscarBien> createState() => _PantallaBuscarBienState();
}

class _PantallaBuscarBienState extends State<PantallaBuscarBien> {
  final _controladorCodigo = TextEditingController();
  String? _mensajeResultado;
  bool _resultadoPositivo = false;
  bool _cargando = false;

  @override
  void dispose() {
    _controladorCodigo.dispose();
    super.dispose();
  }

  Future<void> _buscarBien() async {
    final codigoIngresado = _controladorCodigo.text;

    // 1. Sanitizar la entrada
    final codigoSanitizado = SanitizadorEntrada.normalizarCodigo(
      codigoIngresado,
    );

    // 2. Validar contra lista blanca
    final resultadoValidacion = ValidadoresSeguridad.validarCodigoBien(
      codigoSanitizado,
    );

    if (!resultadoValidacion.esValido) {
      setState(() {
        _mensajeResultado = resultadoValidacion.mensaje;
        _resultadoPositivo = false;
      });
      return;
    }

    setState(() {
      _cargando = true;
      _mensajeResultado = null;
    });

    final elementosApi = Provider.of<ServicioElementosApi>(
      context,
      listen: false,
    );

    // 3. Buscar en el backend
    final resultado = await elementosApi.buscarPorCodigoBien(codigoSanitizado);

    if (!mounted) return;

    setState(() {
      _cargando = false;
    });

    if (resultado.exito && resultado.datos != null) {
      final bien = resultado.datos!;
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              builder: (_) => PantallaDetalleBien(elemento: bien),
            ),
          )
          .then((_) {
            setState(() {
              _controladorCodigo.clear();
              _mensajeResultado = null;
            });
          });
    } else {
      setState(() {
        _resultadoPositivo = false;
        if (resultado.sesionExpirada) {
          _mensajeResultado = 'Sesión expirada. Por favor reingrese.';
        } else if (resultado.noEncontrado) {
          _mensajeResultado = 'Bien no encontrado.';
        } else if (resultado.errorConexion) {
          _mensajeResultado = 'Error de conexión. Intente nuevamente.';
        } else {
          _mensajeResultado = resultado.mensajeSeguro;
        }
      });
    }
  }

  Future<void> _abrirEscaneo() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaEscaner(
          alDetectarCodigo: (codigo) async {
            _controladorCodigo.text = codigo;
            await _buscarBien();
          },
        ),
      ),
    );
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
      appBar: AppBar(title: const Text('Buscar Bien')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Instrucciones
              Card(
                color: TemaAplicacion.fondoClaro,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Ingrese el código del bien para buscarlo en el inventario. Solo se aceptan letras, números y guion.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Campo de búsqueda
              Text(
                'Código del Bien',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              CampoSeguro(
                etiqueta: 'Ej: BIE-001',
                controlador: _controladorCodigo,
                textoAyuda: 'Formato: XXX-### (3-20 caracteres)',
              ),
              const SizedBox(height: 20),

              // Resultado del mensaje
              if (_mensajeResultado != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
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
                        const SizedBox(width: 12),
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
              BotonPrincipal(
                etiqueta: _cargando ? 'Buscando...' : '🔍 Buscar',
                alPresionar: _buscarBien,
                estaDeshabilitado: _cargando,
              ),
              const SizedBox(height: 12),
              BotonPrincipal(
                etiqueta: '📷 Escanear código',
                alPresionar: _abrirEscaneo,
                esBotonSecundario: true,
                estaDeshabilitado: _cargando,
              ),
              const SizedBox(height: 12),
              BotonPrincipal(
                etiqueta: 'Limpiar',
                alPresionar: _limpiarBusqueda,
                esBotonSecundario: true,
                estaDeshabilitado: _cargando,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
