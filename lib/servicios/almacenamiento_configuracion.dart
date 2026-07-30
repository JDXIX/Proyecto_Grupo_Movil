import 'package:shared_preferences/shared_preferences.dart';

/// Almacena y recupera la URL del servidor usando SharedPreferences.
/// La URL no es un secreto; el JWT sí lo es y se almacena por separado.
class AlmacenamientoConfiguracion {
  static const String _claveUrl = 'api_base_url';

  /// Guarda la URL del servidor.
  static Future<void> guardarUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveUrl, url.trim());
  }

  /// Obtiene la URL guardada, o null si no existe.
  static Future<String?> obtenerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_claveUrl);
  }

  /// Elimina la URL guardada.
  static Future<void> limpiarUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_claveUrl);
  }
}
