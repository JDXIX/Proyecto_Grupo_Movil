import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modelos/estado_revision_local.dart';

/// Almacenamiento local no sensible para el estado de revisiones activas.
/// Separa el estado de la revisión por cada ID de usuario para evitar mezclas.
class AlmacenamientoRevision {
  static const String _prefijoClave = 'revision_local_';

  /// Guarda el estado de la revisión local de un usuario.
  static Future<void> guardarEstado(EstadoRevisionLocal estado) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(estado.toJson());
    await prefs.setString('$_prefijoClave${estado.usuarioId}', jsonStr);
  }

  /// Recupera el estado de la revisión local de un usuario específico.
  static Future<EstadoRevisionLocal?> obtenerEstado(String usuarioId) async {
    if (usuarioId.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('$_prefijoClave$usuarioId');
    if (jsonStr == null || jsonStr.isEmpty) return null;

    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) {
        return EstadoRevisionLocal.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  /// Elimina el estado de la revisión local de un usuario (al finalizar o cancelar).
  static Future<void> limpiarEstado(String usuarioId) async {
    if (usuarioId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefijoClave$usuarioId');
  }
}
