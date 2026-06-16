enum EstadoRevision { pendiente, revisado }

class Bien {
  final String codigo;
  final String codigoBarras;
  final String nombre;
  final String descripcion;
  final String responsable;
  final String ubicacion;
  EstadoRevision estadoRevision;
  final String observacionSeguridad;

  Bien({
    required this.codigo,
    required this.codigoBarras,
    required this.nombre,
    required this.descripcion,
    required this.responsable,
    required this.ubicacion,
    required this.estadoRevision,
    required this.observacionSeguridad,
  });

  String obtenerEstadoFormato() {
    return estadoRevision == EstadoRevision.revisado ? 'Revisado' : 'Pendiente';
  }
}
