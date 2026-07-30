/// Utilidad para construir la URL completa de una imagen
/// a partir de su ruta o ID y la URL base del servidor.
class ConstructorUrlImagen {
  /// Obtiene la URL completa para la imagen.
  /// Si la ruta ya es una URL absoluta, la devuelve.
  /// Si es una ruta relativa que comienza con/api/imagenes o es un UUID,
  /// construye la URL absoluta correspondiente.
  static String? obtenerUrl(String? urlBase, String? rutaImagen) {
    if (rutaImagen == null || rutaImagen.trim().isEmpty) return null;
    final ruta = rutaImagen.trim();

    // Si ya es una URL completa, respetarla.
    if (ruta.startsWith('http://') || ruta.startsWith('https://')) {
      return ruta;
    }

    if (urlBase == null || urlBase.trim().isEmpty) return null;
    final base = urlBase.trim().endsWith('/')
        ? urlBase.trim().substring(0, urlBase.trim().length - 1)
        : urlBase.trim();

    // Si es un UUID (longitud 36 y caracteres hexadecimales separados por guiones)
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );

    if (uuidRegex.hasMatch(ruta)) {
      return '$base/api/imagenes/$ruta';
    }

    // Si es una ruta relativa
    final rutaLimpia = ruta.startsWith('/') ? ruta : '/$ruta';
    return '$base$rutaLimpia';
  }
}
