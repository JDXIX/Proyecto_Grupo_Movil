import '../modelos/usuario.dart';

class ServicioAutenticacionSimulado {
  static final ServicioAutenticacionSimulado _instancia =
      ServicioAutenticacionSimulado._interno();

  Usuario? _usuarioActual;
  bool _sesionActiva = false;

  // Credenciales simples para el prototipo
  static const String _usuarioValido = 'jordy';
  static const String _contrasenaValida = 'Movil2026';
  static const String _nombreUsuario = 'Jordy Quimbita';
  static const String _rolUsuario = 'Revisor';

  ServicioAutenticacionSimulado._interno();

  factory ServicioAutenticacionSimulado() {
    return _instancia;
  }

  /// Intenta iniciar sesión con las credenciales proporcionadas.
  /// Devuelve true si las credenciales son correctas, false en caso contrario.
  /// En producción, esto se conectaría a una API segura con autenticación tokenizada.
  bool iniciarSesion(String usuario, String contrasena) {
    if (usuario == _usuarioValido && contrasena == _contrasenaValida) {
      _usuarioActual = Usuario(
        usuario: _usuarioValido,
        nombre: _nombreUsuario,
        rol: _rolUsuario,
      );
      _sesionActiva = true;
      return true;
    }
    return false;
  }

  /// Cierra la sesión actual.
  void cerrarSesion() {
    _usuarioActual = null;
    _sesionActiva = false;
  }

  /// Retorna el usuario actualmente autenticado o null si no hay sesión.
  Usuario? obtenerUsuarioActual() {
    return _usuarioActual;
  }

  /// Verifica si hay una sesión activa.
  bool tieneSesion() {
    return _sesionActiva && _usuarioActual != null;
  }
}
