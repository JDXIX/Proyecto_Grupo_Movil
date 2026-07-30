import 'package:flutter/foundation.dart';
import '../modelos/resultado_api.dart';
import '../modelos/sesion.dart';
import 'cliente_api.dart';
import 'almacenamiento_sesion.dart';

/// Servicio de Autenticación real integrado con el backend.
class ServicioAutenticacionApi extends ChangeNotifier {
  final ClienteApi _clienteApi;
  final AlmacenamientoSesion _almacenamientoSesion;

  Sesion? _sesionActual;
  bool _inicializado = false;

  ServicioAutenticacionApi({
    required ClienteApi clienteApi,
    required AlmacenamientoSesion almacenamientoSesion,
  }) : _clienteApi = clienteApi,
       _almacenamientoSesion = almacenamientoSesion;

  Sesion? get sesionActual => _sesionActual;
  bool get tieneSesion => _sesionActual != null && !_sesionActual!.estaExpirada;
  bool get esInicializado => _inicializado;

  /// Carga la sesión guardada en el almacenamiento seguro al iniciar la app.
  Future<void> cargarSesionInicial() async {
    if (_inicializado) return;
    try {
      final sesion = await _almacenamientoSesion.obtenerSesion();
      if (sesion != null && !sesion.estaExpirada) {
        _sesionActual = sesion;
      } else {
        _sesionActual = null;
      }
    } catch (_) {
      _sesionActual = null;
    } finally {
      _inicializado = true;
      notifyListeners();
    }
  }

  /// Realiza el registro de un nuevo usuario.
  /// No permite elegir rol (el backend lo define automáticamente).
  Future<ResultadoApi<String>> registrar({
    required String cedula,
    required String nombre,
    required String email,
    required String password,
  }) async {
    final body = {
      'cedula': cedula,
      'nombre': nombre,
      'email': email,
      'password': password,
    };

    final resultado = await _clienteApi.post<String>(
      '/api/auth/registro',
      cuerpo: body,
      requiereAuth: false,
      parser: (json) {
        if (json is Map && json.containsKey('mensaje')) {
          return json['mensaje'].toString();
        }
        return 'Cuenta creada con éxito.';
      },
    );

    return resultado;
  }

  /// Inicia sesión con correo y contraseña.
  /// Almacena el JWT devuelto por el backend de manera segura.
  Future<ResultadoApi<Sesion>> iniciarSesion({
    required String email,
    required String password,
  }) async {
    final body = {'email': email, 'password': password};

    final resultado = await _clienteApi.post<Sesion>(
      '/api/auth/login',
      cuerpo: body,
      requiereAuth: false,
      parser: (json) {
        if (json is Map && json.containsKey('token')) {
          final token = json['token'].toString();
          final sesionDecodificada = AlmacenamientoSesion.decodificarToken(
            token,
          );
          if (sesionDecodificada == null) {
            throw Exception('Token inválido devuelto por el servidor.');
          }
          return sesionDecodificada;
        }
        throw Exception('El servidor no devolvió un token válido.');
      },
    );

    if (resultado.exito && resultado.datos != null) {
      _sesionActual = resultado.datos;
      await _almacenamientoSesion.guardarSesion(_sesionActual!);
      notifyListeners();
    }

    return resultado;
  }

  /// Cierra la sesión activa borrando el JWT.
  Future<void> cerrarSesion() async {
    _sesionActual = null;
    await _almacenamientoSesion.limpiarSesion();
    notifyListeners();
  }

  /// Fuerza el cierre de sesión si se recibe un 401 (Token expirado).
  void forzarCierrePorExpiracion() {
    _sesionActual = null;
    _almacenamientoSesion.limpiarSesion();
    notifyListeners();
  }
}
