import 'package:flutter/foundation.dart';
import '../modelos/resultado_api.dart';
import '../modelos/revision.dart';
import '../modelos/estado_revision_local.dart';
import 'cliente_api.dart';
import 'almacenamiento_revision.dart';
import 'servicio_elementos_api.dart';

/// Servicio para gestionar los procesos de Revisión física y Auditoría.
/// Mantiene y sincroniza el estado de la revisión en curso localmente y con el servidor.
class ServicioRevisionesApi extends ChangeNotifier {
  final ClienteApi _clienteApi;
  final ServicioElementosApi _elementosApi;

  EstadoRevisionLocal? _estadoLocal;
  bool _cargando = false;

  ServicioRevisionesApi({
    required ClienteApi clienteApi,
    required ServicioElementosApi elementosApi,
  }) : _clienteApi = clienteApi,
       _elementosApi = elementosApi;

  EstadoRevisionLocal? get estadoLocal => _estadoLocal;
  bool get cargando => _cargando;

  /// Inicializa el estado local de revisión para el usuario actual.
  /// 1. Busca en el servidor una revisión propia "EnCurso".
  /// 2. Si existe, verifica si coincide con la guardada localmente o la sincroniza.
  /// 3. Si no existe, limpia cualquier residuo local.
  Future<ResultadoApi<Revision?>> inicializarOContinuarRevision(
    String usuarioId,
  ) async {
    _cargando = true;
    notifyListeners();

    try {
      // 1. Obtener todas las revisiones
      final resultadoList = await _clienteApi.get<List<Revision>>(
        '/api/revisiones',
        parser: (json) {
          if (json is List) {
            return json.map((r) => Revision.fromJson(r)).toList();
          }
          return [];
        },
      );

      if (!resultadoList.exito) {
        _cargando = false;
        notifyListeners();
        return ResultadoApi.error(
          mensaje: resultadoList.mensajeSeguro,
          codigoHttp: resultadoList.codigoHttp,
          errorConexion: resultadoList.errorConexion,
          timeout: resultadoList.timeout,
          sesionExpirada: resultadoList.sesionExpirada,
        );
      }

      final revisiones = resultadoList.datos ?? [];
      // Buscar revisión en curso propia
      Revision? revisionActiva;
      for (final r in revisiones) {
        if (r.estado == 'EnCurso' && r.usuarioId == usuarioId) {
          revisionActiva = r;
          break;
        }
      }

      // Obtener total de elementos del inventario
      int totalElementos = 0;
      final resultadoElementos = await _elementosApi.obtenerElementos();
      if (resultadoElementos.exito) {
        totalElementos = resultadoElementos.datos?.length ?? 0;
      }

      if (revisionActiva != null) {
        // Cargar estado local
        final local = await AlmacenamientoRevision.obtenerEstado(usuarioId);
        if (local != null && local.revisionId == revisionActiva.id) {
          _estadoLocal = local.copiarCon(totalConocido: totalElementos);
        } else {
          // Si no hay local o pertenece a otra revisión, inicializar uno nuevo
          _estadoLocal = EstadoRevisionLocal(
            usuarioId: usuarioId,
            revisionId: revisionActiva.id,
            codigosConfirmados: {},
            totalConocido: totalElementos,
            fechaActualizacion: DateTime.now(),
          );
        }
        await AlmacenamientoRevision.guardarEstado(_estadoLocal!);
      } else {
        // No hay revisión activa en el servidor, limpiar local
        _estadoLocal = null;
        await AlmacenamientoRevision.limpiarEstado(usuarioId);
      }

      _cargando = false;
      notifyListeners();
      return ResultadoApi.exitoso(datos: revisionActiva);
    } catch (_) {
      _cargando = false;
      notifyListeners();
      return ResultadoApi.error(mensaje: 'Error al inicializar la auditoría.');
    }
  }

  /// Crea una nueva sesión de auditoría en el backend.
  Future<ResultadoApi<Revision>> iniciarRevision(String usuarioId) async {
    _cargando = true;
    notifyListeners();

    // Crear la cabecera en el servidor
    final resultado = await _clienteApi.post<Revision>(
      '/api/revisiones',
      parser: (json) {
        if (json is Map && json.containsKey('id')) {
          // El endpoint CrearRevision retorna { "id": "..." }
          // Construimos un objeto preliminar
          return Revision(
            id: json['id'].toString(),
            usuarioId: usuarioId,
            estado: 'EnCurso',
            fechaInicio: DateTime.now(),
          );
        }
        throw Exception('No se recibió el ID de la revisión.');
      },
    );

    if (resultado.exito && resultado.datos != null) {
      final revisionNueva = resultado.datos!;

      // Obtener total de elementos del inventario
      int totalElementos = 0;
      final resultadoElementos = await _elementosApi.obtenerElementos();
      if (resultadoElementos.exito) {
        totalElementos = resultadoElementos.datos?.length ?? 0;
      }

      _estadoLocal = EstadoRevisionLocal(
        usuarioId: usuarioId,
        revisionId: revisionNueva.id,
        codigosConfirmados: {},
        totalConocido: totalElementos,
        fechaActualizacion: DateTime.now(),
      );

      await AlmacenamientoRevision.guardarEstado(_estadoLocal!);
    }

    _cargando = false;
    notifyListeners();
    return resultado;
  }

  /// Registra el escaneo de un código de bien en la revisión activa.
  /// Retorna un resultado de la operación.
  Future<ResultadoApi<void>> escanearCodigo(String codigoBien) async {
    final estado = _estadoLocal;
    if (estado == null) {
      return ResultadoApi.error(
        mensaje: 'No hay ninguna sesión de revisión activa.',
      );
    }

    final codigoSanitizado = codigoBien.trim().toUpperCase();

    // Validar localmente contra lista blanca antes de enviar al servidor
    if (codigoSanitizado.isEmpty) {
      return ResultadoApi.error(
        mensaje: 'El código del bien no puede estar vacío.',
      );
    }

    // Verificar si ya está en nuestro set local
    if (estado.codigosConfirmados.contains(codigoSanitizado)) {
      return ResultadoApi.error(
        mensaje: 'El bien ya fue revisado anteriormente.',
        codigoHttp: 409,
        conflicto: true,
      );
    }

    _cargando = true;
    notifyListeners();

    final body = {'codigoBien': codigoSanitizado};
    final resultado = await _clienteApi.post<void>(
      '/api/revisiones/${estado.revisionId}/escanear',
      cuerpo: body,
      aceptarCuerpoVacio: true,
    );

    _cargando = false;

    if (resultado.exito) {
      // 200 OK: Agregar al Set local e incrementar
      estado.codigosConfirmados.add(codigoSanitizado);
      _estadoLocal = estado.copiarCon(
        codigosConfirmados: estado.codigosConfirmados,
      );
      await AlmacenamientoRevision.guardarEstado(_estadoLocal!);
      notifyListeners();
      return resultado;
    } else {
      // Manejar errores
      if (resultado.conflicto) {
        // 409 Conflict: El servidor indica que ya fue revisado.
        // Lo añadimos al set local si no estaba para evitar discrepancias.
        estado.codigosConfirmados.add(codigoSanitizado);
        _estadoLocal = estado.copiarCon(
          codigosConfirmados: estado.codigosConfirmados,
        );
        await AlmacenamientoRevision.guardarEstado(_estadoLocal!);
        notifyListeners();
      } else if (resultado.codigoHttp == 400 || resultado.codigoHttp == 404) {
        // Si el ID de revisión es inválido o no existe en el servidor (p. ej. DB reiniciada)
        // Limpiamos nuestro estado local.
        await limpiarEstadoInconsistente(estado.usuarioId);
      }
      notifyListeners();
      return resultado;
    }
  }

  /// Clausura definitivamente la sesión de revisión activa en el backend.
  Future<ResultadoApi<FinalizarResponse>> finalizarRevision() async {
    final estado = _estadoLocal;
    if (estado == null) {
      return ResultadoApi.error(
        mensaje: 'No hay ninguna sesión de revisión activa.',
      );
    }

    _cargando = true;
    notifyListeners();

    final resultado = await _clienteApi.post<FinalizarResponse>(
      '/api/revisiones/${estado.revisionId}/finalizar',
      parser: (json) {
        if (json is Map) {
          return FinalizarResponse(
            id: (json['id'] ?? '').toString(),
            estado: (json['estado'] ?? '').toString(),
            elementosFaltantes:
                (json['elementosFaltantes'] as num?)?.toInt() ?? 0,
          );
        }
        throw Exception('Respuesta inesperada al finalizar.');
      },
    );

    if (resultado.exito) {
      // Limpiar sesión activa
      await AlmacenamientoRevision.limpiarEstado(estado.usuarioId);
      _estadoLocal = null;
    } else if (resultado.codigoHttp == 400 || resultado.codigoHttp == 404) {
      // Si la revisión no existe o está cerrada en backend, limpiamos local.
      await limpiarEstadoInconsistente(estado.usuarioId);
    }

    _cargando = false;
    notifyListeners();
    return resultado;
  }

  /// Limpia la revisión activa local en memoria y almacenamiento.
  Future<void> limpiarEstadoInconsistente(String usuarioId) async {
    _estadoLocal = null;
    await AlmacenamientoRevision.limpiarEstado(usuarioId);
    notifyListeners();
  }

  /// Limpia la referencia en memoria al cerrar sesión
  void cerrarSesion() {
    _estadoLocal = null;
    notifyListeners();
  }
}

class FinalizarResponse {
  final String id;
  final String estado;
  final int elementosFaltantes;

  const FinalizarResponse({
    required this.id,
    required this.estado,
    required this.elementosFaltantes,
  });
}
