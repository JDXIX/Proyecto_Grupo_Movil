import 'dart:io';
import '../modelos/resultado_api.dart';
import 'cliente_api.dart';

/// Servicio real para subir imágenes al servidor.
class ServicioImagenesApi {
  final ClienteApi _clienteApi;

  const ServicioImagenesApi({required ClienteApi clienteApi})
    : _clienteApi = clienteApi;

  /// Sube un archivo de imagen al backend utilizando multipart/form-data.
  /// Retorna el ID (UUID) asignado a la imagen cargada.
  Future<ResultadoApi<String>> subirImagen(
    String rutaArchivo,
    String nombreArchivo,
    String mimeType,
  ) async {
    final file = File(rutaArchivo);
    if (!await file.exists()) {
      return ResultadoApi.error(
        mensaje: 'El archivo de imagen no existe localmente.',
      );
    }

    final tamanioBytes = await file.length();
    // Validar tamaño máximo (5 MB = 5 * 1024 * 1024 bytes)
    if (tamanioBytes > 5 * 1024 * 1024) {
      return ResultadoApi.error(
        mensaje: 'La imagen excede el límite máximo de 5MB.',
      );
    }

    // El backend exige el campo multipart con el nombre exacto 'Archivo'
    return await _clienteApi.subirArchivo<String>(
      '/api/imagenes',
      nombreCampo: 'Archivo',
      rutaArchivo: rutaArchivo,
      nombreArchivo: nombreArchivo,
      mimeType: mimeType,
      parser: (json) {
        if (json is Map && json.containsKey('id')) {
          return json['id'].toString();
        }
        throw Exception('Respuesta inesperada al subir la imagen.');
      },
    );
  }
}
