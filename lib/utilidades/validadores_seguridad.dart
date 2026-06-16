import '../modelos/resultado_validacion.dart';

class ValidadoresSeguridad {
  /// Lista blanca para códigos de bien: permite solo letras mayúsculas, números y guion.
  /// Formato esperado: BIE-001, LAP-100, etc.
  static const String _patronCodigoBien = r'^[A-Z0-9-]{3,20}$';

  /// Patrones conocidos de ataque para detección de entradas sospechosas.
  static const List<String> _patronesAtaque = [
    r"'",
    r'"',
    r'--',
    r';',
    r'=',
    r'/',
    r'{',
    r'}',
    r'(',
    r')',
    r'<',
    r'>',
    r'alert',
    r'script',
    r'onerror',
    r'onclick',
    r'drop',
    r'insert',
    r'update',
    r'delete',
    r'select',
    r'union',
    r'or',
    r'and',
  ];

  /// Valida el usuario siguiendo reglas de seguridad.
  /// - No vacío
  /// - Entre 4 y 20 caracteres
  /// - Solo letras, números, punto, guion y guion bajo
  static ResultadoValidacion validarUsuario(String usuario) {
    usuario = usuario.trim();

    if (usuario.isEmpty) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'El usuario es requerido.',
      );
    }

    if (usuario.length < 4 || usuario.length > 20) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'El usuario debe tener entre 4 y 20 caracteres.',
      );
    }

    // Lista blanca: solo letras, números, punto, guion y guion bajo
    RegExp patronUsuario = RegExp(r'^[a-zA-Z0-9._-]+$');
    if (!patronUsuario.hasMatch(usuario)) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'El usuario contiene caracteres no permitidos.',
      );
    }

    return const ResultadoValidacion(
      esValido: true,
      mensaje: 'Usuario válido.',
    );
  }

  /// Valida la contraseña siguiendo reglas de seguridad.
  /// - No vacía
  /// - Mínimo 6 caracteres
  static ResultadoValidacion validarContrasena(String contrasena) {
    if (contrasena.isEmpty) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'La contraseña es requerida.',
      );
    }

    if (contrasena.length < 6) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'La contraseña debe tener mínimo 6 caracteres.',
      );
    }

    return const ResultadoValidacion(
      esValido: true,
      mensaje: 'Contraseña válida.',
    );
  }

  /// Valida el código de bien aplicando lista blanca.
  /// Patrón: [A-Z0-9-]{3,20}
  /// Ejemplo válido: BIE-001, LAP-100, MON-200
  static ResultadoValidacion validarCodigoBien(String codigo) {
    codigo = codigo.trim().toUpperCase();

    if (codigo.isEmpty) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'El código del bien es requerido.',
      );
    }

    if (codigo.length < 3 || codigo.length > 20) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'El código debe tener entre 3 y 20 caracteres.',
      );
    }

    // Lista blanca: solo letras mayúsculas, números y guion
    RegExp patron = RegExp(_patronCodigoBien);
    if (!patron.hasMatch(codigo)) {
      return ResultadoValidacion(
        esValido: false,
        mensaje: 'Entrada rechazada por no cumplir el formato permitido.',
        tipo: 'listaBlanca',
      );
    }

    return const ResultadoValidacion(esValido: true, mensaje: 'Código válido.');
  }

  /// Detecta patrones típicos de ataque en la entrada.
  /// Esta función complementa la validación por lista blanca.
  static bool esEntradaSospechosa(String valor) {
    String valorMin = valor.toLowerCase();

    for (String patron in _patronesAtaque) {
      if (valorMin.contains(patron.toLowerCase())) {
        return true;
      }
    }

    return false;
  }

  /// Retorna un mensaje seguro basado en el tipo de error.
  /// No expone información técnica de la aplicación.
  static String obtenerMensajeSeguro(String tipoError) {
    switch (tipoError) {
      case 'usuarioInvalido':
        return 'El usuario ingresado no es válido.';
      case 'contrasenaIncorrecta':
        return 'Credenciales inválidas. Verifique la información ingresada.';
      case 'usuarioNoEncontrado':
        return 'Credenciales inválidas. Verifique la información ingresada.';
      case 'bienNoEncontrado':
        return 'El código del bien no fue encontrado en el inventario.';
      case 'listaBlanca':
        return 'Entrada rechazada por no cumplir el formato permitido.';
      case 'falloSeguro':
        return 'La operación no pudo completarse. Intente nuevamente.';
      default:
        return 'Se presentó un problema. Intente nuevamente.';
    }
  }
}
