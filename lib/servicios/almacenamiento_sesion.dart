import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../modelos/sesion.dart';

/// Almacena y recupera la sesión JWT de forma segura con flutter_secure_storage.
/// No almacena contraseñas. No imprime tokens.
class AlmacenamientoSesion {
  static const _claveToken = 'jwt_token';
  static const _claveUsuarioId = 'usuario_id';
  static const _claveEmail = 'usuario_email';
  static const _claveRol = 'usuario_rol';
  static const _claveExpiracion = 'token_exp';

  final FlutterSecureStorage _storage;

  AlmacenamientoSesion({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// Guarda la sesión de forma segura.
  Future<void> guardarSesion(Sesion sesion) async {
    await _storage.write(key: _claveToken, value: sesion.token);
    await _storage.write(key: _claveUsuarioId, value: sesion.usuarioId);
    await _storage.write(key: _claveEmail, value: sesion.email);
    await _storage.write(key: _claveRol, value: sesion.rol);
    await _storage.write(
      key: _claveExpiracion,
      value: sesion.expiracion.toIso8601String(),
    );
  }

  /// Recupera la sesión guardada. Retorna null si no hay sesión o si expiró.
  Future<Sesion?> obtenerSesion() async {
    final token = await _storage.read(key: _claveToken);
    if (token == null || token.isEmpty) return null;

    final usuarioId = await _storage.read(key: _claveUsuarioId) ?? '';
    final email = await _storage.read(key: _claveEmail) ?? '';
    final rol = await _storage.read(key: _claveRol) ?? '';
    final expStr = await _storage.read(key: _claveExpiracion);

    DateTime expiracion;
    if (expStr != null) {
      expiracion = DateTime.tryParse(expStr) ?? DateTime.now();
    } else {
      expiracion = DateTime.now();
    }

    final sesion = Sesion(
      token: token,
      usuarioId: usuarioId,
      email: email,
      rol: rol,
      expiracion: expiracion,
    );

    // Validar expiración
    if (sesion.estaExpirada) {
      await limpiarSesion();
      return null;
    }

    return sesion;
  }

  /// Obtiene solo el token JWT.
  Future<String?> obtenerToken() async {
    return await _storage.read(key: _claveToken);
  }

  /// Limpia toda la sesión de forma segura.
  Future<void> limpiarSesion() async {
    await _storage.delete(key: _claveToken);
    await _storage.delete(key: _claveUsuarioId);
    await _storage.delete(key: _claveEmail);
    await _storage.delete(key: _claveRol);
    await _storage.delete(key: _claveExpiracion);
  }

  /// Extrae los claims del JWT sin verificar la firma (se confía en el backend).
  static Sesion? decodificarToken(String token) {
    try {
      final partes = token.split('.');
      if (partes.length != 3) return null;

      String payload = partes[1];
      // Agregar padding base64
      final resto = payload.length % 4;
      if (resto > 0) {
        payload += '=' * (4 - resto);
      }

      final decoded = utf8.decode(base64Url.decode(payload));
      final Map<String, dynamic> claims = jsonDecode(decoded);

      final sub = claims['sub']?.toString() ?? '';
      final email = claims['email']?.toString() ?? '';

      // El backend usa ClaimTypes.Role que se serializa como
      // "http://schemas.microsoft.com/ws/2008/06/identity/claims/role"
      String rol = '';
      if (claims.containsKey('role')) {
        rol = claims['role'].toString();
      } else if (claims.containsKey(
        'http://schemas.microsoft.com/ws/2008/06/identity/claims/role',
      )) {
        rol =
            claims['http://schemas.microsoft.com/ws/2008/06/identity/claims/role']
                .toString();
      }

      final exp = claims['exp'];
      DateTime expiracion;
      if (exp is int) {
        expiracion = DateTime.fromMillisecondsSinceEpoch(
          exp * 1000,
          isUtc: true,
        );
      } else {
        expiracion = DateTime.now().add(const Duration(hours: 1));
      }

      return Sesion(
        token: token,
        usuarioId: sub,
        email: email,
        rol: rol,
        expiracion: expiracion,
      );
    } catch (_) {
      return null;
    }
  }
}
