import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../modelos/resultado_api.dart';
import '../configuracion/configuracion_api.dart';
import 'almacenamiento_sesion.dart';

/// Cliente HTTP centralizado.
/// - URL base dinámica.
/// - Authorization Bearer.
/// - Content-Type / Accept / UTF-8.
/// - Timeout configurable.
/// - Manejo seguro de errores.
/// - Multipart.
/// - Logs de desarrollo sin información sensible.
class ClienteApi {
  final AlmacenamientoSesion _almacenamientoSesion;
  final ConfiguracionApi _configuracion;
  final http.Client _httpClient;

  static const Duration _timeoutNormal = Duration(seconds: 15);
  static const Duration _timeoutImagen = Duration(seconds: 45);

  ClienteApi({
    required AlmacenamientoSesion almacenamientoSesion,
    required ConfiguracionApi configuracion,
    http.Client? httpClient,
  }) : _almacenamientoSesion = almacenamientoSesion,
       _configuracion = configuracion,
       _httpClient = httpClient ?? http.Client();

  /// Obtiene la URL base actual.
  String? get urlBase => _configuracion.urlBase;

  /// Verifica si hay URL configurada.
  bool get tieneUrl => _configuracion.tieneUrl;

  /// Obtiene el token directamente para peticiones externas (por ejemplo, imágenes)
  Future<String?> getTokenDirecto() => _almacenamientoSesion.obtenerToken();

  /// Ejecuta un GET directo con cliente HTTP interno
  Future<http.Response> ejecutarGetDirecto(
    Uri uri,
    Map<String, String> headers,
  ) {
    return _httpClient.get(uri, headers: headers).timeout(_timeoutNormal);
  }

  // ── GET ──────────────────────────────────────────────────────────────────

  Future<ResultadoApi<T>> get<T>(
    String ruta, {
    T Function(dynamic)? parser,
    bool requiereAuth = true,
    Duration? timeout,
  }) async {
    return _ejecutar<T>(
      metodo: 'GET',
      ruta: ruta,
      parser: parser,
      requiereAuth: requiereAuth,
      timeout: timeout ?? _timeoutNormal,
    );
  }

  // ── POST ─────────────────────────────────────────────────────────────────

  Future<ResultadoApi<T>> post<T>(
    String ruta, {
    Map<String, dynamic>? cuerpo,
    T Function(dynamic)? parser,
    bool requiereAuth = true,
    Duration? timeout,
    bool aceptarCuerpoVacio = false,
  }) async {
    return _ejecutar<T>(
      metodo: 'POST',
      ruta: ruta,
      cuerpo: cuerpo,
      parser: parser,
      requiereAuth: requiereAuth,
      timeout: timeout ?? _timeoutNormal,
      aceptarCuerpoVacio: aceptarCuerpoVacio,
    );
  }

  // ── PUT ──────────────────────────────────────────────────────────────────

  Future<ResultadoApi<T>> put<T>(
    String ruta, {
    Map<String, dynamic>? cuerpo,
    T Function(dynamic)? parser,
    bool requiereAuth = true,
    Duration? timeout,
  }) async {
    return _ejecutar<T>(
      metodo: 'PUT',
      ruta: ruta,
      cuerpo: cuerpo,
      parser: parser,
      requiereAuth: requiereAuth,
      timeout: timeout ?? _timeoutNormal,
    );
  }

  // ── DELETE ───────────────────────────────────────────────────────────────

  Future<ResultadoApi<T>> delete<T>(
    String ruta, {
    T Function(dynamic)? parser,
    bool requiereAuth = true,
    Duration? timeout,
  }) async {
    return _ejecutar<T>(
      metodo: 'DELETE',
      ruta: ruta,
      parser: parser,
      requiereAuth: requiereAuth,
      timeout: timeout ?? _timeoutNormal,
    );
  }

  // ── MULTIPART ────────────────────────────────────────────────────────────

  Future<ResultadoApi<T>> postMultipart<T>(
    String ruta, {
    required String nombreCampo,
    required String rutaArchivo,
    required String contentType,
    T Function(dynamic)? parser,
    bool requiereAuth = true,
  }) async {
    final base = urlBase;
    if (base == null) {
      return ResultadoApi.error(
        mensaje: 'No hay servidor configurado.',
        errorConexion: true,
      );
    }

    try {
      final url = Uri.parse('$base$ruta');
      final request = http.MultipartRequest('POST', url);

      // Headers de auth
      if (requiereAuth) {
        final token = await _almacenamientoSesion.obtenerToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }

      // Agregar archivo
      final partes = contentType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          nombreCampo,
          rutaArchivo,
          contentType: partes.length == 2
              ? MediaType(partes[0], partes[1])
              : MediaType('application', 'octet-stream'),
        ),
      );

      // Enviar con timeout
      final streamedResponse = await request.send().timeout(_timeoutImagen);
      final response = await http.Response.fromStream(streamedResponse);

      return _procesarRespuesta<T>(response, parser, false);
    } on SocketException {
      return ResultadoApi.error(
        mensaje: 'No se pudo conectar al servidor.',
        errorConexion: true,
      );
    } on TimeoutException {
      return ResultadoApi.error(
        mensaje: 'La operación tardó demasiado. Intente nuevamente.',
        timeout: true,
      );
    } catch (_) {
      return ResultadoApi.error(
        mensaje: 'Se presentó un problema al subir el archivo.',
      );
    }
  }

  /// Sube un archivo multipart de forma directa.
  Future<ResultadoApi<T>> subirArchivo<T>(
    String ruta, {
    required String nombreCampo,
    required String rutaArchivo,
    required String nombreArchivo,
    required String mimeType,
    T Function(dynamic)? parser,
    bool requiereAuth = true,
  }) async {
    final base = urlBase;
    if (base == null) {
      return ResultadoApi.error(
        mensaje: 'No hay servidor configurado.',
        errorConexion: true,
      );
    }

    try {
      final url = Uri.parse('$base$ruta');
      final request = http.MultipartRequest('POST', url);

      if (requiereAuth) {
        final token = await _almacenamientoSesion.obtenerToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }

      final partes = mimeType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          nombreCampo,
          rutaArchivo,
          filename: nombreArchivo,
          contentType: partes.length == 2
              ? MediaType(partes[0], partes[1])
              : MediaType('application', 'octet-stream'),
        ),
      );

      final streamedResponse = await request.send().timeout(_timeoutImagen);
      final response = await http.Response.fromStream(streamedResponse);

      return _procesarRespuesta<T>(response, parser, false);
    } on SocketException {
      return ResultadoApi.error(
        mensaje: 'No se pudo conectar al servidor.',
        errorConexion: true,
      );
    } on TimeoutException {
      return ResultadoApi.error(
        mensaje: 'La carga de imagen tardó demasiado.',
        timeout: true,
      );
    } catch (_) {
      return ResultadoApi.error(
        mensaje: 'Se presentó un problema al subir el archivo.',
      );
    }
  }

  // ── CORE ─────────────────────────────────────────────────────────────────

  Future<ResultadoApi<T>> _ejecutar<T>({
    required String metodo,
    required String ruta,
    Map<String, dynamic>? cuerpo,
    T Function(dynamic)? parser,
    required bool requiereAuth,
    required Duration timeout,
    bool aceptarCuerpoVacio = false,
  }) async {
    final base = urlBase;
    if (base == null) {
      return ResultadoApi.error(
        mensaje: 'No hay servidor configurado.',
        errorConexion: true,
      );
    }

    try {
      final url = Uri.parse('$base$ruta');
      final headers = <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      };

      if (requiereAuth) {
        final token = await _almacenamientoSesion.obtenerToken();
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      http.Response response;

      switch (metodo) {
        case 'GET':
          response = await _httpClient
              .get(url, headers: headers)
              .timeout(timeout);
          break;
        case 'POST':
          response = await _httpClient
              .post(
                url,
                headers: headers,
                body: cuerpo != null ? jsonEncode(cuerpo) : null,
              )
              .timeout(timeout);
          break;
        case 'PUT':
          response = await _httpClient
              .put(
                url,
                headers: headers,
                body: cuerpo != null ? jsonEncode(cuerpo) : null,
              )
              .timeout(timeout);
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(url, headers: headers)
              .timeout(timeout);
          break;
        default:
          return ResultadoApi.error(mensaje: 'Método HTTP no soportado.');
      }

      return _procesarRespuesta<T>(response, parser, aceptarCuerpoVacio);
    } on SocketException {
      return ResultadoApi.error(
        mensaje: 'No se pudo conectar al servidor. Verifique la configuración.',
        errorConexion: true,
      );
    } on TimeoutException {
      return ResultadoApi.error(
        mensaje: 'La operación tardó demasiado. Intente nuevamente.',
        timeout: true,
      );
    } on HttpException {
      return ResultadoApi.error(
        mensaje: 'Error de comunicación con el servidor.',
        errorConexion: true,
      );
    } catch (_) {
      return ResultadoApi.error(
        mensaje: 'Se presentó un problema. Intente nuevamente.',
      );
    }
  }

  ResultadoApi<T> _procesarRespuesta<T>(
    http.Response response,
    T Function(dynamic)? parser,
    bool aceptarCuerpoVacio,
  ) {
    final codigo = response.statusCode;

    // Sesión expirada
    if (codigo == 401) {
      return ResultadoApi.error(
        mensaje: 'La sesión expiró. Inicie sesión nuevamente.',
        codigoHttp: 401,
        sesionExpirada: true,
      );
    }

    // Forbidden
    if (codigo == 403) {
      return ResultadoApi.error(
        mensaje: 'No tiene permiso para realizar esta acción.',
        codigoHttp: 403,
      );
    }

    // Not Found
    if (codigo == 404) {
      return ResultadoApi.error(
        mensaje: 'El recurso no fue encontrado.',
        codigoHttp: 404,
        noEncontrado: true,
      );
    }

    // Conflict
    if (codigo == 409) {
      String mensajeConflicto = 'El recurso ya existe.';
      try {
        final body = response.body;
        if (body.isNotEmpty) {
          final decoded = jsonDecode(body);
          if (decoded is Map && decoded.containsKey('mensaje')) {
            mensajeConflicto = decoded['mensaje'].toString();
          } else if (decoded is String) {
            mensajeConflicto = decoded;
          }
        }
      } catch (_) {}
      return ResultadoApi.error(
        mensaje: mensajeConflicto,
        codigoHttp: 409,
        conflicto: true,
      );
    }

    // Too Many Requests
    if (codigo == 429) {
      String mensaje429 = 'Cuenta temporalmente bloqueada. Intente más tarde.';
      try {
        final body = response.body;
        if (body.isNotEmpty) {
          final decoded = jsonDecode(body);
          if (decoded is Map && decoded.containsKey('mensaje')) {
            mensaje429 = decoded['mensaje'].toString();
          }
        }
      } catch (_) {}
      return ResultadoApi.error(mensaje: mensaje429, codigoHttp: 429);
    }

    // Bad Request
    if (codigo == 400) {
      String mensaje400 = 'La solicitud no es válida.';
      try {
        final body = response.body;
        if (body.isNotEmpty) {
          final decoded = jsonDecode(body);
          if (decoded is Map && decoded.containsKey('mensaje')) {
            mensaje400 = decoded['mensaje'].toString();
          } else if (decoded is String) {
            mensaje400 = decoded;
          }
        }
      } catch (_) {}
      return ResultadoApi.error(mensaje: mensaje400, codigoHttp: 400);
    }

    // Server Error
    if (codigo >= 500) {
      return ResultadoApi.error(
        mensaje: 'Error interno del servidor. Intente más tarde.',
        codigoHttp: codigo,
      );
    }

    // Éxito (200, 201, etc.)
    if (codigo >= 200 && codigo < 300) {
      if (parser != null) {
        final body = response.body;
        if (body.isEmpty) {
          if (aceptarCuerpoVacio) {
            return ResultadoApi.exitoso(codigoHttp: codigo);
          }
          return ResultadoApi.exitoso(codigoHttp: codigo);
        }
        try {
          final decoded = jsonDecode(body);
          final datos = parser(decoded);
          return ResultadoApi.exitoso(datos: datos, codigoHttp: codigo);
        } catch (_) {
          return ResultadoApi.error(
            mensaje: 'Error al procesar la respuesta del servidor.',
            codigoHttp: codigo,
          );
        }
      }
      return ResultadoApi.exitoso(codigoHttp: codigo);
    }

    return ResultadoApi.error(
      mensaje: 'Respuesta inesperada del servidor.',
      codigoHttp: codigo,
    );
  }

  /// Cierra el cliente HTTP.
  void cerrar() {
    _httpClient.close();
  }
}
