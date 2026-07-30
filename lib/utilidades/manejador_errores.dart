import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../modelos/resultado_api.dart';

/// Manejador centralizado de errores para presentar mensajes seguros al usuario.
/// Nunca expone stack traces, SQL, rutas de archivos ni tokens JWT.
class ManejadorErrores {
  /// Retorna un mensaje amigable según el código de estado HTTP o la excepción.
  static String obtenerMensajeError(dynamic error) {
    if (error is SocketException) {
      return 'No se pudo establecer conexión con el servidor. Verifique su conexión de red o la IP configurada.';
    } else if (error is TimeoutException) {
      return 'Tiempo de espera agotado. El servidor está tardando demasiado en responder.';
    } else if (error is HttpException) {
      return 'Error de protocolo HTTP. No se pudo comunicar con el servidor.';
    } else if (error is FormatException) {
      return 'Error al procesar los datos recibidos (Formato no válido).';
    } else if (error is http.Response) {
      return _obtenerMensajeDeCodigo(error.statusCode, error.body);
    }
    return 'Se presentó un problema inesperado. Por favor, intente nuevamente.';
  }

  static String _obtenerMensajeDeCodigo(int statusCode, String body) {
    switch (statusCode) {
      case 400:
        return 'Petición inválida. Verifique los datos ingresados.';
      case 401:
        return 'La sesión ha expirado o sus credenciales son incorrectas.';
      case 403:
        return 'No tiene autorización para realizar esta acción.';
      case 404:
        return 'El recurso solicitado no fue encontrado.';
      case 409:
        return 'Ocurrió un conflicto. El recurso ya existe o fue procesado.';
      case 429:
        return 'Demasiadas solicitudes. La cuenta está temporalmente bloqueada.';
      case 500:
        return 'Error interno en el servidor. Por favor, intente más tarde.';
      default:
        return 'Respuesta inesperada del servidor (Código $statusCode).';
    }
  }

  /// Mapea un ResultadoApi fallido a un mensaje para mostrar en la interfaz.
  static String obtenerMensajeDeResultado(ResultadoApi resultado) {
    if (resultado.errorConexion) {
      return 'No hay conexión con el servidor. Verifique la IP y puerto.';
    }
    if (resultado.timeout) {
      return 'Tiempo de espera agotado.';
    }
    if (resultado.sesionExpirada) {
      return 'La sesión expiró. Por favor, vuelva a iniciar sesión.';
    }
    return resultado.mensajeSeguro ?? 'Ocurrió un error. Intente nuevamente.';
  }
}
