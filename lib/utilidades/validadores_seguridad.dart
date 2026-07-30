import '../modelos/resultado_validacion.dart';
import 'validador_cedula.dart';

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

  /// Valida el usuario (nombre de usuario) siguiendo reglas de seguridad.
  static ResultadoValidacion validarNombreUsuario(String nombre) {
    nombre = nombre.trim();
    if (nombre.isEmpty) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'El nombre es requerido.',
      );
    }
    if (nombre.length < 3 || nombre.length > 50) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'El nombre debe tener entre 3 y 50 caracteres.',
      );
    }
    return const ResultadoValidacion(esValido: true, mensaje: 'Nombre válido.');
  }

  /// Valida el correo electrónico contra la regex del backend.
  static ResultadoValidacion validarEmail(String email) {
    email = email.trim();
    if (email.isEmpty) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'El correo electrónico es requerido.',
      );
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(email)) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'El formato del correo electrónico no es válido.',
      );
    }
    return const ResultadoValidacion(esValido: true, mensaje: 'Correo válido.');
  }

  /// Valida la contraseña según las reglas de complejidad del backend.
  /// - Mínimo 8 caracteres
  /// - Incluir una mayúscula, un número y un carácter especial
  static ResultadoValidacion validarContrasena(String contrasena) {
    if (contrasena.isEmpty) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'La contraseña es requerida.',
      );
    }
    // Regex del backend: ^(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).{8,}$
    final regex = RegExp(r'^(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).{8,}$');
    if (!regex.hasMatch(contrasena)) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje:
            'La contraseña debe tener al menos 8 caracteres, una mayúscula, un número y un carácter especial.',
      );
    }
    return const ResultadoValidacion(
      esValido: true,
      mensaje: 'Contraseña válida.',
    );
  }

  /// Valida la cédula usando el algoritmo módulo 10.
  static ResultadoValidacion validarCedula(String cedula) {
    cedula = cedula.trim();
    if (cedula.isEmpty) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'La cédula es requerida.',
      );
    }
    if (!ValidadorCedula.validar(cedula)) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'Cédula inválida.',
      );
    }
    return const ResultadoValidacion(esValido: true, mensaje: 'Cédula válida.');
  }

  /// Valida el código de bien aplicando la lista blanca.
  /// Patrón: [A-Z0-9-]{3,20}
  static ResultadoValidacion validarCodigoBien(String codigo) {
    codigo = codigo.trim().toUpperCase();

    if (codigo.isEmpty) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'El código del bien es requerido.',
      );
    }

    if (codigo.length < 3 || codigo.length > 20) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'El código debe tener entre 3 y 20 caracteres.',
      );
    }

    RegExp patron = RegExp(_patronCodigoBien);
    if (!patron.hasMatch(codigo)) {
      return const ResultadoValidacion(
        esValido: false,
        mensaje: 'Entrada rechazada por no cumplir el formato permitido.',
        tipo: 'listaBlanca',
      );
    }

    return const ResultadoValidacion(esValido: true, mensaje: 'Código válido.');
  }

  /// Detecta patrones típicos de ataque en la entrada.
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
