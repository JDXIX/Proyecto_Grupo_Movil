/// Resultado genérico de una operación con la API.
/// Encapsula éxito, datos, código HTTP y mensajes seguros.
class ResultadoApi<T> {
  final bool exito;
  final int? codigoHttp;
  final T? datos;
  final String? mensajeSeguro;
  final bool errorConexion;
  final bool timeout;
  final bool sesionExpirada;
  final bool conflicto;
  final bool noEncontrado;

  const ResultadoApi({
    required this.exito,
    this.codigoHttp,
    this.datos,
    this.mensajeSeguro,
    this.errorConexion = false,
    this.timeout = false,
    this.sesionExpirada = false,
    this.conflicto = false,
    this.noEncontrado = false,
  });

  factory ResultadoApi.exitoso({T? datos, int? codigoHttp}) {
    return ResultadoApi(
      exito: true,
      datos: datos,
      codigoHttp: codigoHttp ?? 200,
    );
  }

  factory ResultadoApi.error({
    String? mensaje,
    int? codigoHttp,
    bool errorConexion = false,
    bool timeout = false,
    bool sesionExpirada = false,
    bool conflicto = false,
    bool noEncontrado = false,
  }) {
    return ResultadoApi(
      exito: false,
      codigoHttp: codigoHttp,
      mensajeSeguro: mensaje ?? 'Se presentó un problema. Intente nuevamente.',
      errorConexion: errorConexion,
      timeout: timeout,
      sesionExpirada: sesionExpirada,
      conflicto: conflicto,
      noEncontrado: noEncontrado,
    );
  }
}
