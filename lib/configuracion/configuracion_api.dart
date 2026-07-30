import 'package:flutter/foundation.dart';
import '../utilidades/validadores_seguridad.dart';

/// Gestión de la URL base configurable para la API.
/// Orden de resolución:
/// 1. URL guardada en el dispositivo (SharedPreferences).
/// 2. Variable de compilación: --dart-define=API_BASE_URL=http://IP:PUERTO
/// 3. null (sin URL predeterminada peligrosa).
class ConfiguracionApi extends ChangeNotifier {
  static const String _claveUrl = 'api_base_url';

  /// URL base de compilación (si fue proporcionada).
  static const String? _urlCompilacion = bool.hasEnvironment('API_BASE_URL')
      ? String.fromEnvironment('API_BASE_URL')
      : null;

  String? _urlGuardada;
  bool _inicializado = false;

  /// Inicializar leyendo desde almacenamiento.
  /// Se llama con el valor guardado en SharedPreferences.
  void inicializar(String? urlGuardada) {
    _urlGuardada = urlGuardada;
    _inicializado = true;
  }

  /// Obtiene la URL base activa.
  String? get urlBase {
    // 1. URL guardada en dispositivo
    if (_urlGuardada != null && _urlGuardada!.isNotEmpty) {
      return _normalizarUrl(_urlGuardada!);
    }
    // 2. Variable de compilación
    if (_urlCompilacion != null && _urlCompilacion.isNotEmpty) {
      return _normalizarUrl(_urlCompilacion);
    }
    // 3. Sin URL predeterminada
    return null;
  }

  bool get tieneUrl => urlBase != null;
  bool get estaInicializado => _inicializado;
  String get claveAlmacenamiento => _claveUrl;

  /// Actualiza la URL guardada.
  void actualizarUrl(String url) {
    _urlGuardada = url;
    notifyListeners();
  }

  /// Elimina la URL guardada.
  void limpiarUrl() {
    _urlGuardada = null;
    notifyListeners();
  }

  /// Normaliza la URL: trim y quitar barra final.
  static String _normalizarUrl(String url) {
    String normalizada = url.trim();
    while (normalizada.endsWith('/')) {
      normalizada = normalizada.substring(0, normalizada.length - 1);
    }
    return normalizada;
  }

  /// Valida que una URL tenga formato correcto para la API.
  static ResultadoValidacionUrl validarUrl(String url) {
    url = url.trim();

    if (url.isEmpty) {
      return ResultadoValidacionUrl(
        esValida: false,
        mensaje: 'La URL no puede estar vacía.',
      );
    }

    // Validar protocolo
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return ResultadoValidacionUrl(
        esValida: false,
        mensaje: 'La URL debe comenzar con http:// o https://',
      );
    }

    Uri? uri;
    try {
      uri = Uri.parse(url);
    } catch (_) {
      return ResultadoValidacionUrl(
        esValida: false,
        mensaje: 'El formato de la URL no es válido.',
      );
    }

    // Validar host
    if (uri.host.isEmpty) {
      return ResultadoValidacionUrl(
        esValida: false,
        mensaje: 'Debe especificar una dirección IP o nombre del host.',
      );
    }

    // Validar puerto
    if (uri.hasPort) {
      if (uri.port < 1 || uri.port > 65535) {
        return ResultadoValidacionUrl(
          esValida: false,
          mensaje: 'El puerto debe estar entre 1 y 65535.',
        );
      }
    }

    return ResultadoValidacionUrl(
      esValida: true,
      mensaje: 'URL válida.',
      urlNormalizada: _normalizarUrl(url),
    );
  }

  /// Construye la URL de un endpoint completa.
  static String? construirEndpoint(String? urlBase, String ruta) {
    if (urlBase == null) return null;
    final base = _normalizarUrl(urlBase);
    final rutaLimpia = ruta.startsWith('/') ? ruta : '/$ruta';
    return '$base$rutaLimpia';
  }
}

class ResultadoValidacionUrl {
  final bool esValida;
  final String mensaje;
  final String? urlNormalizada;

  const ResultadoValidacionUrl({
    required this.esValida,
    required this.mensaje,
    this.urlNormalizada,
  });
}
