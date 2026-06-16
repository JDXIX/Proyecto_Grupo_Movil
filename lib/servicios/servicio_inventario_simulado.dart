import '../modelos/bien.dart';

class ServicioInventarioSimulado {
  static final ServicioInventarioSimulado _instancia =
      ServicioInventarioSimulado._interno();

  late List<Bien> _bienes;

  ServicioInventarioSimulado._interno() {
    _inicializarBienes();
  }

  factory ServicioInventarioSimulado() {
    return _instancia;
  }

  /// Inicializa la lista de bienes simulados.
  void _inicializarBienes() {
    _bienes = [
      Bien(
        codigo: 'BIE-001',
        codigoBarras: '6921765432100',
        nombre: 'Computadora Portátil',
        descripcion: 'Laptop HP EliteBook 15 pulgadas',
        responsable: 'Juan Pérez',
        ubicacion: 'Oficina Principal',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Equipo sin daño aparente',
      ),
      Bien(
        codigo: 'BIE-002',
        codigoBarras: '6921765432101',
        nombre: 'Monitor',
        descripcion: 'Monitor Dell UltraSharp 27 pulgadas',
        responsable: 'María García',
        ubicacion: 'Área de Desarrollo',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Pantalla limpia, cables organizados',
      ),
      Bien(
        codigo: 'BIE-003',
        codigoBarras: '6921765432102',
        nombre: 'Teclado Mecánico',
        descripcion: 'Teclado mecanico RGB personalizado',
        responsable: 'Carlos López',
        ubicacion: 'Área de Desarrollo',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Todas las teclas funcionan correctamente',
      ),
      Bien(
        codigo: 'LAP-100',
        codigoBarras: '6921765432103',
        nombre: 'Laptop Lenovo',
        descripcion: 'Lenovo ThinkPad X13 Gen 3',
        responsable: 'Ana Martínez',
        ubicacion: 'Teletrabajo',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Batería en buen estado',
      ),
      Bien(
        codigo: 'MON-200',
        codigoBarras: '6921765432104',
        nombre: 'Monitor LG',
        descripcion: 'LG 24 pulgadas Full HD',
        responsable: 'Roberto Silva',
        ubicacion: 'Sala de Conferencias',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Puertos HDMI y DisplayPort funcionales',
      ),
      Bien(
        codigo: 'IMP-300',
        codigoBarras: '6921765432105',
        nombre: 'Impresora Multifuncional',
        descripcion: 'Canon ImageRunner 2730i',
        responsable: 'Sandra González',
        ubicacion: 'Área Administrativa',
        estadoRevision: EstadoRevision.revisado,
        observacionSeguridad: 'Bandeja de papel sin atascos',
      ),
      Bien(
        codigo: 'TEC-400',
        codigoBarras: '6921765432106',
        nombre: 'Proyector',
        descripcion: 'Epson EB-2250U Profesional',
        responsable: 'Miguel Rodríguez',
        ubicacion: 'Sala de Reuniones 1',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Control remoto funcionando',
      ),
      Bien(
        codigo: 'MOU-500',
        codigoBarras: '6921765432107',
        nombre: 'Mouse Inalámbrico',
        descripcion: 'Logitech MX Master 3S',
        responsable: 'Patricia Ramírez',
        ubicacion: 'Área de Desarrollo',
        estadoRevision: EstadoRevision.pendiente,
        observacionSeguridad: 'Batería con carga completa',
      ),
    ];
  }

  /// Obtiene la lista completa de bienes.
  List<Bien> obtenerBienes() {
    return List.from(_bienes);
  }

  /// Busca un bien por su código.
  /// El código se recibe ya sanitizado y validado.
  Bien? buscarPorCodigo(String codigo) {
    try {
      return _bienes.firstWhere((bien) => bien.codigo == codigo);
    } catch (e) {
      return null;
    }
  }

  /// Busca un bien por su código de barras.
  Bien? buscarPorCodigoBarras(String codigoBarras) {
    try {
      return _bienes.firstWhere((bien) => bien.codigoBarras == codigoBarras);
    } catch (e) {
      return null;
    }
  }

  /// Registra la revisión de un bien.
  /// Implementa lógica de fallo seguro: no permite duplicados.
  /// Retorna un mensaje indicando el resultado de la operación.
  String registrarRevision(String codigo) {
    Bien? bien = buscarPorCodigo(codigo);

    if (bien == null) {
      return 'El bien no fue encontrado.';
    }

    if (bien.estadoRevision == EstadoRevision.revisado) {
      return 'Este bien ya fue revisado anteriormente. El contador no fue modificado.';
    }

    // Cambiar estado a revisado
    bien.estadoRevision = EstadoRevision.revisado;
    return 'Revisión registrada exitosamente.';
  }

  /// Obtiene el total de bienes en el inventario.
  int obtenerTotalBienes() {
    return _bienes.length;
  }

  /// Obtiene el total de bienes revisados.
  int obtenerTotalRevisados() {
    return _bienes
        .where((bien) => bien.estadoRevision == EstadoRevision.revisado)
        .length;
  }

  /// Obtiene el total de bienes pendientes de revisión.
  int obtenerTotalPendientes() {
    return _bienes
        .where((bien) => bien.estadoRevision == EstadoRevision.pendiente)
        .length;
  }

  /// Reinicia el estado de todos los bienes a pendiente.
  /// Útil para pruebas durante el desarrollo.
  void reiniciarBienes() {
    for (var bien in _bienes) {
      bien.estadoRevision = EstadoRevision.pendiente;
    }
  }
}
