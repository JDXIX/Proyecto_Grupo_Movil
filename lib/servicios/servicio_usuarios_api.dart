import '../modelos/resultado_api.dart';
import '../modelos/usuario.dart';
import 'cliente_api.dart';

/// Servicio real para interactuar con los Usuarios del backend y obtener
/// sus datos (por ejemplo, para resolver propietarios de bienes).
/// Implementa caché local en memoria para no repetir consultas innecesarias.
class ServicioUsuariosApi {
  final ClienteApi _clienteApi;

  // Caché en memoria durante la sesión activa
  static final Map<String, String> _cacheNombres = {};

  const ServicioUsuariosApi({required ClienteApi clienteApi})
    : _clienteApi = clienteApi;

  /// Obtiene un usuario por su ID (UUID).
  Future<ResultadoApi<Usuario>> obtenerPorId(String id) async {
    return await _clienteApi.get<Usuario>(
      '/api/usuarios/$id',
      parser: (json) => Usuario.fromJson(json),
    );
  }

  /// Resuelve el nombre del custodio/propietario por su ID.
  /// Primero busca en el caché local; si no se encuentra, consulta la API
  /// y almacena el resultado en el caché.
  Future<String> obtenerNombrePropietario(String usuarioId) async {
    if (usuarioId.isEmpty) return 'Sin asignar';

    // Buscar en caché
    if (_cacheNombres.containsKey(usuarioId)) {
      return _cacheNombres[usuarioId]!;
    }

    try {
      final resultado = await obtenerPorId(usuarioId);
      if (resultado.exito && resultado.datos != null) {
        final nombre = resultado.datos!.nombre;
        _cacheNombres[usuarioId] = nombre;
        return nombre;
      }
    } catch (_) {}

    return 'Usuario ($usuarioId)';
  }

  /// Limpia la caché local (por ejemplo, al cerrar sesión).
  static void limpiarCache() {
    _cacheNombres.clear();
  }
}
