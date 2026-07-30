/// Estado local de una revisión activa.
/// Permite rastrear el progreso de escaneo cuando el backend no expone
/// el detalle completo de RevisionDetalles.
class EstadoRevisionLocal {
  final String usuarioId;
  final String revisionId;
  final Set<String> codigosConfirmados;
  final int totalConocido;
  final DateTime fechaActualizacion;

  const EstadoRevisionLocal({
    required this.usuarioId,
    required this.revisionId,
    required this.codigosConfirmados,
    required this.totalConocido,
    required this.fechaActualizacion,
  });

  int get revisados => codigosConfirmados.length;
  int get pendientes {
    final p = totalConocido - revisados;
    return p < 0 ? 0 : p;
  }

  EstadoRevisionLocal copiarCon({
    Set<String>? codigosConfirmados,
    int? totalConocido,
  }) {
    return EstadoRevisionLocal(
      usuarioId: usuarioId,
      revisionId: revisionId,
      codigosConfirmados: codigosConfirmados ?? this.codigosConfirmados,
      totalConocido: totalConocido ?? this.totalConocido,
      fechaActualizacion: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuarioId': usuarioId,
      'revisionId': revisionId,
      'codigosConfirmados': codigosConfirmados.toList(),
      'totalConocido': totalConocido,
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  factory EstadoRevisionLocal.fromJson(Map<String, dynamic> json) {
    final codigos = <String>{};
    final lista = json['codigosConfirmados'];
    if (lista is List) {
      for (final item in lista) {
        codigos.add(item.toString());
      }
    }
    return EstadoRevisionLocal(
      usuarioId: (json['usuarioId'] ?? '').toString(),
      revisionId: (json['revisionId'] ?? '').toString(),
      codigosConfirmados: codigos,
      totalConocido: (json['totalConocido'] as num?)?.toInt() ?? 0,
      fechaActualizacion:
          DateTime.tryParse(json['fechaActualizacion']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
