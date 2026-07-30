/// Modelo de Elemento alineado con el backend.
/// Campos: id, codigoBien, nombreBien, serie, modelo, marcaRazaOtros,
/// ubicacion, rutaImagen, usuarioIdPropietario.
class Elemento {
  final String id;
  final String codigoBien;
  final String nombreBien;
  final String? serie;
  final String? modelo;
  final String? marcaRazaOtros;
  final String? ubicacion;
  final String? rutaImagen;
  final String usuarioIdPropietario;

  const Elemento({
    required this.id,
    required this.codigoBien,
    required this.nombreBien,
    this.serie,
    this.modelo,
    this.marcaRazaOtros,
    this.ubicacion,
    this.rutaImagen,
    required this.usuarioIdPropietario,
  });

  factory Elemento.fromJson(Map<String, dynamic> json) {
    return Elemento(
      id: (json['id'] ?? '').toString(),
      codigoBien: (json['codigoBien'] ?? '').toString(),
      nombreBien: (json['nombreBien'] ?? '').toString(),
      serie: json['serie']?.toString(),
      modelo: json['modelo']?.toString(),
      marcaRazaOtros: json['marcaRazaOtros']?.toString(),
      ubicacion: json['ubicacion']?.toString(),
      rutaImagen: json['rutaImagen']?.toString(),
      usuarioIdPropietario: (json['usuarioIdPropietario'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigoBien': codigoBien,
      'nombreBien': nombreBien,
      if (serie != null) 'serie': serie,
      if (modelo != null) 'modelo': modelo,
      if (marcaRazaOtros != null) 'marcaRazaOtros': marcaRazaOtros,
      if (ubicacion != null) 'ubicacion': ubicacion,
      if (rutaImagen != null) 'rutaImagen': rutaImagen,
    };
  }
}
