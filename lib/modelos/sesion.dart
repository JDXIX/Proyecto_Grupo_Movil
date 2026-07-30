/// Representa la sesión activa del usuario autenticado.
/// Se construye a partir de los claims del JWT.
class Sesion {
  final String usuarioId;
  final String email;
  final String rol;
  final DateTime expiracion;
  final String token;

  const Sesion({
    required this.usuarioId,
    required this.email,
    required this.rol,
    required this.expiracion,
    required this.token,
  });

  bool get estaExpirada => DateTime.now().toUtc().isAfter(expiracion);

  bool get esAdmin => rol == 'Admin';
  bool get esUser => rol == 'User';
}
