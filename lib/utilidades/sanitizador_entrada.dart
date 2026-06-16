class SanitizadorEntrada {
  /// Limpia espacios en blanco al inicio y final de la entrada.
  /// No realiza transformaciones que cambien el contenido significativamente.
  static String limpiarTextoBasico(String valor) {
    return valor.trim();
  }

  /// Normaliza un código de bien eliminando espacios y convirtiendo a mayúsculas.
  /// No agrega ni elimina caracteres peligrosos; eso es responsabilidad del validador.
  static String normalizarCodigo(String valor) {
    String limpiado = valor.trim();
    return limpiado.toUpperCase();
  }

  /// Limpia entrada de usuario: trim y validación básica
  static String limpiarUsuario(String valor) {
    return valor.trim();
  }

  /// Limpia entrada de contraseña
  static String limpiarContrasena(String valor) {
    return valor.trim();
  }
}
