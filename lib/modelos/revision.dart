/// Modelo de Revisión alineado con el backend.
class Revision {
  final String id;
  final String usuarioId;
  final String estado;
  final DateTime fechaInicio;
  final DateTime? fechaFin;

  const Revision({
    required this.id,
    required this.usuarioId,
    required this.estado,
    required this.fechaInicio,
    this.fechaFin,
  });

  bool get estaEnCurso => estado == 'EnCurso';
  bool get estaCompletada => estado == 'Completada';
  bool get estaIncompleta => estado == 'Incompleta';

  factory Revision.fromJson(Map<String, dynamic> json) {
    return Revision(
      id: (json['id'] ?? '').toString(),
      usuarioId: (json['usuarioId'] ?? '').toString(),
      estado: (json['estado'] ?? '').toString(),
      fechaInicio: _parsearFecha(json['fechaInicio']) ?? DateTime.now(),
      fechaFin: _parsearFecha(json['fechaFin']),
    );
  }

  static DateTime? _parsearFecha(dynamic valor) {
    if (valor == null) return null;
    try {
      return DateTime.parse(valor.toString());
    } catch (_) {
      return null;
    }
  }
}
