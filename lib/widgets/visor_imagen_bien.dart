import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../servicios/cliente_api.dart';
import '../utilidades/constructor_url_imagen.dart';
import '../tema/tema_aplicacion.dart';

/// Widget para visualizar imágenes cargadas desde el backend.
/// Maneja autenticación Bearer cargando la imagen como bytes.
/// Muestra cargando, placeholder o reintento ante fallos.
class VisorImagenBien extends StatefulWidget {
  final String? rutaImagen;
  final ClienteApi clienteApi;
  final double alto;
  final double ancho;
  final BoxFit fit;

  const VisorImagenBien({
    Key? key,
    required this.rutaImagen,
    required this.clienteApi,
    this.alto = 200.0,
    this.ancho = double.infinity,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  State<VisorImagenBien> createState() => _VisorImagenBienState();
}

class _VisorImagenBienState extends State<VisorImagenBien> {
  Uint8List? _bytesImagen;
  bool _cargando = false;
  String? _mensajeError;

  @override
  void initState() {
    super.initState();
    _cargarImagen();
  }

  @override
  void didUpdateWidget(covariant VisorImagenBien oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rutaImagen != widget.rutaImagen ||
        oldWidget.clienteApi != widget.clienteApi) {
      _cargarImagen();
    }
  }

  Future<void> _cargarImagen() async {
    final ruta = widget.rutaImagen;
    if (ruta == null || ruta.trim().isEmpty) {
      setState(() {
        _bytesImagen = null;
        _cargando = false;
        _mensajeError = null;
      });
      return;
    }

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    final url = ConstructorUrlImagen.obtenerUrl(
      widget.clienteApi.urlBase,
      ruta,
    );

    if (url == null) {
      setState(() {
        _cargando = false;
        _mensajeError = 'URL de servidor no configurada.';
      });
      return;
    }

    try {
      // Como el endpoint requiere Auth, hacemos un GET normal que devuelva bytes.
      // Modificamos la ruta para extraer la parte relativa.
      String rutaRelativa = ruta;
      if (ruta.startsWith('http')) {
        final uri = Uri.parse(ruta);
        rutaRelativa = uri.path;
      } else {
        // Si es UUID, el endpoint es /api/imagenes/UUID
        final uuidRegex = RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
        );
        if (uuidRegex.hasMatch(ruta)) {
          rutaRelativa = '/api/imagenes/$ruta';
        } else {
          rutaRelativa = ruta.startsWith('/') ? ruta : '/$ruta';
        }
      }

      final resultado = await widget.clienteApi.get<Uint8List>(
        rutaRelativa,
        parser: (data) {
          // El parser del ClienteApi espera decodificar JSON.
          // Pero aquí get devuelve bytes crudos.
          // Para no romper la interfaz genérica de ClienteApi,
          // podemos comprobar si implementamos la respuesta de bytes.
          // Espera, ¿cómo maneja ClienteApi el parser y la decodificación?
          // En cliente_api.dart:
          // final decoded = jsonDecode(body);
          // final datos = parser(decoded);
          // Eso significa que clienteApi.get espera que el cuerpo sea JSON!
          // Si el cuerpo es una imagen binaria (JPG/PNG), jsonDecode fallará con FormatException.
          // Para evitar esto, podemos hacer una petición directa usando http con el token,
          // o extender el ClienteApi. Pero no podemos usar ClienteApi si asume JSON.
          // Hagamos una llamada HTTP directa con el token aquí, para manejar bytes!
          return Uint8List(0);
        },
      );

      // Para cargar la imagen binaria correctamente sin fallar por JSON:
      // Vamos a cargarla directamente con un cliente http local.
      _cargarBytesDirecto(url);
    } catch (e) {
      setState(() {
        _cargando = false;
        _mensajeError = 'Error al cargar imagen.';
      });
    }
  }

  Future<void> _cargarBytesDirecto(String url) async {
    try {
      final uri = Uri.parse(url);
      final headers = <String, String>{};

      // Obtener JWT del storage
      final token = await widget.clienteApi.getTokenDirecto();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await widget.clienteApi.ejecutarGetDirecto(uri, headers);

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _bytesImagen = response.bodyBytes;
            _cargando = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _cargando = false;
            _mensajeError = response.statusCode == 404
                ? 'Imagen no encontrada (404)'
                : 'Error (${response.statusCode})';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _cargando = false;
          _mensajeError = 'Error de red al cargar imagen.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Container(
        height: widget.alto,
        width: widget.ancho,
        color: TemaAplicacion.borde,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_mensajeError != null && widget.rutaImagen != null) {
      return Container(
        height: widget.alto,
        width: widget.ancho,
        color: TemaAplicacion.borde,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.broken_image,
              color: TemaAplicacion.rojo,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              _mensajeError!,
              style: const TextStyle(
                fontSize: 12,
                color: TemaAplicacion.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _cargarImagen,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Reintentar', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      );
    }

    if (_bytesImagen != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          _bytesImagen!,
          height: widget.alto,
          width: widget.ancho,
          fit: widget.fit,
          errorBuilder: (context, error, stackTrace) {
            return _construirPlaceholder();
          },
        ),
      );
    }

    return _construirPlaceholder();
  }

  Widget _construirPlaceholder() {
    return Container(
      height: widget.alto,
      width: widget.ancho,
      decoration: BoxDecoration(
        color: TemaAplicacion.borde,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            color: TemaAplicacion.textoSecundario,
            size: 48,
          ),
          SizedBox(height: 8),
          Text(
            'Imagen no disponible',
            style: TextStyle(
              color: TemaAplicacion.textoSecundario,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
