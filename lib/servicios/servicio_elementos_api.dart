import '../modelos/resultado_api.dart';
import '../modelos/elemento.dart';
import 'cliente_api.dart';

/// Servicio real para interactuar con los Elementos del inventario en el backend.
class ServicioElementosApi {
  final ClienteApi _clienteApi;

  const ServicioElementosApi({required ClienteApi clienteApi})
    : _clienteApi = clienteApi;

  /// Obtiene todo el catálogo de elementos del backend.
  Future<ResultadoApi<List<Elemento>>> obtenerElementos() async {
    return await _clienteApi.get<List<Elemento>>(
      '/api/elementos',
      parser: (json) {
        if (json is List) {
          return json.map((e) => Elemento.fromJson(e)).toList();
        }
        return [];
      },
    );
  }

  /// Busca un elemento por su código de bien exacto.
  /// Dado que el backend no expone búsqueda por código de bien en su API,
  /// se obtienen todos los elementos y se filtra localmente por igualdad exacta.
  Future<ResultadoApi<Elemento>> buscarPorCodigoBien(String codigoBien) async {
    final codigoNormalizado = codigoBien.trim().toUpperCase();

    final resultado = await obtenerElementos();

    if (!resultado.exito) {
      return ResultadoApi.error(
        mensaje: resultado.mensajeSeguro,
        codigoHttp: resultado.codigoHttp,
        errorConexion: resultado.errorConexion,
        timeout: resultado.timeout,
        sesionExpirada: resultado.sesionExpirada,
      );
    }

    final elementos = resultado.datos ?? [];
    try {
      final elementoEncontrado = elementos.firstWhere(
        (e) => e.codigoBien.toUpperCase() == codigoNormalizado,
      );
      return ResultadoApi.exitoso(
        datos: elementoEncontrado,
        codigoHttp: resultado.codigoHttp,
      );
    } catch (_) {
      return ResultadoApi.error(
        mensaje: 'El código del bien no fue encontrado en el inventario.',
        codigoHttp: 404,
        noEncontrado: true,
      );
    }
  }

  /// Crea un nuevo elemento en el inventario.
  /// Solo accesible por el rol Admin (controlado visualmente).
  Future<ResultadoApi<String>> crearElemento(Elemento elemento) async {
    final body = elemento.toJson();

    return await _clienteApi.post<String>(
      '/api/elementos',
      cuerpo: body,
      parser: (json) {
        if (json is Map && json.containsKey('id')) {
          return json['id'].toString();
        }
        return '';
      },
    );
  }
}
