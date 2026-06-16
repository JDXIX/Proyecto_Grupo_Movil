class ResultadoValidacion {
  final bool esValido;
  final String mensaje;
  final String? tipo; // Para categorizar el tipo de error

  const ResultadoValidacion({
    required this.esValido,
    required this.mensaje,
    this.tipo,
  });
}
