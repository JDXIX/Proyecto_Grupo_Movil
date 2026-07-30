import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../configuracion/configuracion_api.dart';
import '../servicios/almacenamiento_configuracion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';
import '../tema/tema_aplicacion.dart';

class PantallaConfiguracionServidor extends StatefulWidget {
  const PantallaConfiguracionServidor({Key? key}) : super(key: key);

  @override
  State<PantallaConfiguracionServidor> createState() =>
      _PantallaConfiguracionServidorState();
}

class _PantallaConfiguracionServidorState
    extends State<PantallaConfiguracionServidor> {
  final _formKey = GlobalKey<FormState>();
  String _protocolo = 'http://';
  final _controladorHost = TextEditingController();
  final _controladorPuerto = TextEditingController();

  bool _probandoConexion = false;
  String? _mensajePrueba;
  bool? _pruebaExitosa;

  @override
  void initState() {
    super.initState();
    _cargarValoresActuales();
  }

  @override
  void dispose() {
    _controladorHost.dispose();
    _controladorPuerto.dispose();
    super.dispose();
  }

  Future<void> _cargarValoresActuales() async {
    final config = Provider.of<ConfiguracionApi>(context, listen: false);
    final urlBase = config.urlBase;

    if (urlBase != null) {
      try {
        final uri = Uri.parse(urlBase);
        setState(() {
          _protocolo = urlBase.startsWith('https://') ? 'https://' : 'http://';
          _controladorHost.text = uri.host;
          if (uri.hasPort) {
            _controladorPuerto.text = uri.port.toString();
          } else {
            _controladorPuerto.clear();
          }
        });
      } catch (_) {}
    }
  }

  String get _urlCompleta {
    final host = _controladorHost.text.trim();
    final puerto = _controladorPuerto.text.trim();
    if (host.isEmpty) return '';

    if (puerto.isEmpty) {
      return '$_protocolo$host';
    }
    return '$_protocolo$host:$puerto';
  }

  Future<void> _probarConexion() async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _mensajePrueba = 'URL inválida.';
        _pruebaExitosa = false;
      });
      return;
    }

    final url = _urlCompleta;
    final validacion = ConfiguracionApi.validarUrl(url);
    if (!validacion.esValida) {
      setState(() {
        _mensajePrueba = 'URL inválida: ${validacion.mensaje}';
        _pruebaExitosa = false;
      });
      return;
    }

    setState(() {
      _probandoConexion = true;
      _mensajePrueba = 'Conectando...';
      _pruebaExitosa = null;
    });

    try {
      final endpoint = '${validacion.urlNormalizada}/api/health';
      final response = await http
          .get(Uri.parse(endpoint))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        setState(() {
          _mensajePrueba = 'Conexión correcta.';
          _pruebaExitosa = true;
        });
      } else {
        setState(() {
          _mensajePrueba = 'Respuesta inesperada del servidor.';
          _pruebaExitosa = false;
        });
      }
    } on SocketException {
      setState(() {
        _mensajePrueba = 'Servidor no disponible.';
        _pruebaExitosa = false;
      });
    } on TimeoutException {
      setState(() {
        _mensajePrueba = 'Timeout de conexión.';
        _pruebaExitosa = false;
      });
    } catch (_) {
      setState(() {
        _mensajePrueba = 'Respuesta inesperada.';
        _pruebaExitosa = false;
      });
    } finally {
      setState(() {
        _probandoConexion = false;
      });
    }
  }

  Future<void> _guardarConfiguracion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final url = _urlCompleta;
    final validacion = ConfiguracionApi.validarUrl(url);

    if (!validacion.esValida) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validacion.mensaje),
          backgroundColor: TemaAplicacion.rojo,
        ),
      );
      return;
    }

    final urlNormalizada = validacion.urlNormalizada!;
    await AlmacenamientoConfiguracion.guardarUrl(urlNormalizada);

    // Actualizar configuración en caliente en el Provider
    final config = Provider.of<ConfiguracionApi>(context, listen: false);
    config.actualizarUrl(urlNormalizada);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuración del servidor guardada correctamente.'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.of(context).pop();
  }

  Future<void> _restablecerValores() async {
    await AlmacenamientoConfiguracion.limpiarUrl();
    final config = Provider.of<ConfiguracionApi>(context, listen: false);
    config.limpiarUrl();

    setState(() {
      _protocolo = 'http://';
      _controladorHost.clear();
      _controladorPuerto.clear();
      _mensajePrueba = null;
      _pruebaExitosa = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Se ha restablecido la configuración del servidor.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar Servidor')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Conexión de Red Local',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: TemaAplicacion.verdePrincipal),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Configure la dirección IP de la computadora donde corre el backend ASP.NET Core y el puerto expuesto para que la app se conecte correctamente.',
                          style: TextStyle(
                            fontSize: 13,
                            color: TemaAplicacion.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Protocol Segment
                Text(
                  'Protocolo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('HTTP (Desarrollo)'),
                        value: 'http://',
                        groupValue: _protocolo,
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _protocolo = val);
                          }
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('HTTPS (Producción)'),
                        value: 'https://',
                        groupValue: _protocolo,
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _protocolo = val);
                          }
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Host field
                Text(
                  'Dirección IP o Host',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                CampoSeguro(
                  etiqueta: 'Ej: 192.168.1.50',
                  controlador: _controladorHost,
                  alCambiar: (_) => setState(() {}),
                  validador: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'La dirección IP o host es requerido.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Port field
                Text('Puerto', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                CampoSeguro(
                  etiqueta: 'Ej: 5051',
                  controlador: _controladorPuerto,
                  alCambiar: (_) => setState(() {}),
                  tipoEntrada: TextInputType.number,
                  validador: (val) {
                    if (val != null && val.trim().isNotEmpty) {
                      final p = int.tryParse(val.trim());
                      if (p == null || p < 1 || p > 65535) {
                        return 'Puerto debe estar entre 1 y 65535.';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Live Preview
                Text(
                  'Vista Previa de la URL:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: TemaAplicacion.fondoCodigo,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: TemaAplicacion.borde),
                  ),
                  child: Text(
                    _urlCompleta.isEmpty
                        ? '(Ingrese la dirección IP del servidor)'
                        : _urlCompleta,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      color: _urlCompleta.isEmpty
                          ? TemaAplicacion.textoSecundario
                          : TemaAplicacion.tituloTextoFuerte,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Connection Test Message
                if (_mensajePrueba != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _pruebaExitosa == true
                            ? Colors.green.withOpacity(0.1)
                            : (_pruebaExitosa == false
                                  ? TemaAplicacion.rojo.withOpacity(0.1)
                                  : Colors.blue.withOpacity(0.1)),
                        border: Border.all(
                          color: _pruebaExitosa == true
                              ? Colors.green
                              : (_pruebaExitosa == false
                                    ? TemaAplicacion.rojo
                                    : Colors.blue),
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          if (_probandoConexion)
                            const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Icon(
                              _pruebaExitosa == true
                                  ? Icons.check_circle
                                  : Icons.error_outline,
                              color: _pruebaExitosa == true
                                  ? Colors.green
                                  : TemaAplicacion.rojo,
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _mensajePrueba!,
                              style: TextStyle(
                                color: _pruebaExitosa == true
                                    ? Colors.green
                                    : (_pruebaExitosa == false
                                          ? TemaAplicacion.rojo
                                          : Colors.blue),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Action Buttons
                BotonPrincipal(
                  etiqueta: _probandoConexion
                      ? 'Probando...'
                      : '🔄 Probar Conexión',
                  alPresionar: _probarConexion,
                  estaDeshabilitado: _probandoConexion,
                  esBotonSecundario: true,
                ),
                const SizedBox(height: 12),
                BotonPrincipal(
                  etiqueta: '💾 Guardar',
                  alPresionar: _guardarConfiguracion,
                  estaDeshabilitado: _probandoConexion,
                ),
                const SizedBox(height: 12),
                BotonPrincipal(
                  etiqueta: 'Restablecer',
                  alPresionar: _restablecerValores,
                  estaDeshabilitado: _probandoConexion,
                  esBotonSecundario: true,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
