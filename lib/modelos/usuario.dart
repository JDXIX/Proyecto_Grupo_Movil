/// Modelo de Usuario alineado con el backend.
/// Campos: id, cedula, nombre, email, rol.
class Usuario {
  final String id;
  final String cedula;
  final String nombre;
  final String email;
  final String rol;

  const Usuario({
    required this.id,
    required this.cedula,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  bool get esAdmin => rol == 'Admin';

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id'] ?? '').toString(),
      cedula: (json['cedula'] ?? '').toString(),
      nombre: (json['nombre'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      rol: (json['rol'] ?? '').toString(),
    );
  }
}
