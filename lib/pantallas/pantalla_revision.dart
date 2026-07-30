import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../servicios/servicio_revisiones_api.dart';
import '../servicios/servicio_autenticacion_api.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';
import 'pantalla_escaner.dart';
import 'pantalla_resumen_revision.dart';
import '../modelos/estado_revision_local.dart';

class PantallaRevision extends StatefulWidget {
  const PantallaRevision({Key? key}) : super(key: key);

  @override
  State<PantallaRevision> createState() => _PantallaRevisionState();
}

class _PantallaRevisionState extends State<PantallaRevision> {
  final _controladorManual = TextEditingController();
  String? _usuarioId;
  bool _inicializando = true;
  String? _errorInicializacion;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  @override
  void dispose() {
    _controladorManual.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    final authApi = Provider.of<ServicioAutenticacionApi>(
      context,
      listen: false,
    );
    final usuario = authApi.sesionActual;

    if (usuario == null) {
      setState(() {
        _inicializando = false;
        _errorInicializacion = 'Usuario no autenticado.';
      });
      return;
    }

    _usuarioId = usuario.usuarioId;
    final revisionesApi = Provider.of<ServicioRevisionesApi>(
      context,
      listen: false,
    );

    final resultado = await revisionesApi.inicializarOContinuarRevision(
      _usuarioId!,
    );

    if (mounted) {
      setState(() {
        _inicializando = false;
        if (!resultado.exito) {
          _errorInicializacion = resultado.mensajeSeguro;
        }
      });
    }
  }

  Future<void> _iniciarNuevaRevision() async {
    if (_usuarioId == null) return;

    final revisionesApi = Provider.of<ServicioRevisionesApi>(
      context,
      listen: false,
    );
    final resultado = await revisionesApi.iniciarRevision(_usuarioId!);

    if (!mounted) return;

    if (!resultado.exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultado.mensajeSeguro ?? 'Error al iniciar revisión.',
          ),
          backgroundColor: TemaAplicacion.rojo,
        ),
      );
    }
  }

  Future<void> _enviarCodigo(String codigo) async {
    final revisionesApi = Provider.of<ServicioRevisionesApi>(
      context,
      listen: false,
    );
    final resultado = await revisionesApi.escanearCodigo(codigo);

    if (!mounted) return;

    if (resultado.exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bien registrado correctamente en esta revisión.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      if (resultado.conflicto) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Bien ya revisado'),
            content: Text(
              'El código "$codigo" ya fue escaneado anteriormente en esta revisión.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resultado.mensajeSeguro ?? 'Error al procesar bien.'),
            backgroundColor: TemaAplicacion.rojo,
          ),
        );
      }
    }
  }

  void _registrarManual() {
    final raw = _controladorManual.text;
    final clean = SanitizadorEntrada.normalizarCodigo(raw);
    final val = ValidadoresSeguridad.validarCodigoBien(clean);

    if (!val.esValido) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(val.mensaje),
          backgroundColor: TemaAplicacion.rojo,
        ),
      );
      return;
    }

    _controladorManual.clear();
    _enviarCodigo(clean);
  }

  void _abrirCamaraScanner() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaEscaner(
          alDetectarCodigo: (codigo) async {
            await _enviarCodigo(codigo);
          },
        ),
      ),
    );
  }

  void _confirmarFinalizacion() {
    final revisionesApi = Provider.of<ServicioRevisionesApi>(
      context,
      listen: false,
    );
    final estado = revisionesApi.estadoLocal;
    if (estado == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finalizar Revisión'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Está seguro de que desea clausurar definitivamente esta revisión?',
            ),
            const SizedBox(height: 16),
            Text('• Elementos Totales: ${estado.totalConocido}'),
            Text('• Elementos Revisados: ${estado.revisados}'),
            Text(
              '• Elementos Pendientes: ${estado.pendientes}',
              style: TextStyle(
                color: estado.pendientes > 0
                    ? TemaAplicacion.rojo
                    : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TemaAplicacion.verdePrincipal,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              _ejecutarFinalizacion();
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<void> _ejecutarFinalizacion() async {
    final revisionesApi = Provider.of<ServicioRevisionesApi>(
      context,
      listen: false,
    );
    final resultado = await revisionesApi.finalizarRevision();

    if (!mounted) return;

    if (resultado.exito && resultado.datos != null) {
      final res = resultado.datos!;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PantallaResumenRevision(
            estadoFinal: res.estado,
            faltantes: res.elementosFaltantes,
            fecha: DateTime.now(),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultado.mensajeSeguro ?? 'Error al finalizar revisión.',
          ),
          backgroundColor: TemaAplicacion.rojo,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_inicializando) {
      return Scaffold(
        appBar: AppBar(title: const Text('Auditoría / Revisión')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorInicializacion != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Auditoría / Revisión')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: TemaAplicacion.rojo,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  _errorInicializacion!,
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _inicializando = true;
                      _errorInicializacion = null;
                    });
                    _cargarDatos();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final revisionesApi = Provider.of<ServicioRevisionesApi>(context);
    final estado = revisionesApi.estadoLocal;
    final cargando = revisionesApi.cargando;

    return Scaffold(
      appBar: AppBar(title: const Text('Auditoría Física')),
      body: SafeArea(
        child: estado == null
            ? _construirPantallaIniciar()
            : _construirPantallaAuditoria(estado, cargando),
      ),
    );
  }

  Widget _construirPantallaIniciar() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.playlist_add_check_circle_outlined,
            size: 80,
            color: TemaAplicacion.verdePrincipal,
          ),
          const SizedBox(height: 24),
          Text(
            'Nueva Auditoría Física',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'No tiene ninguna sesión de revisión activa. Inicie una nueva sesión para comenzar a registrar y verificar físicamente los elementos del inventario.',
            style: TextStyle(
              color: TemaAplicacion.textoSecundario,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          BotonPrincipal(
            etiqueta: '🚀 Iniciar Auditoría',
            alPresionar: _iniciarNuevaRevision,
          ),
        ],
      ),
    );
  }

  Widget _construirPantallaAuditoria(EstadoRevisionLocal est, bool cargando) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info session
          Card(
            color: TemaAplicacion.blanco,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sesión Activa',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: TemaAplicacion.verdePrincipal,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: TemaAplicacion.verdePrincipal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'En Curso',
                          style: TextStyle(
                            color: TemaAplicacion.verdePrincipal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ID Auditoría: ${est.revisionId}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: TemaAplicacion.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Counters Grid
          Text(
            'Progreso de Cobertura',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            childAspectRatio: 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              _construirTarjetaContador(
                'Total',
                est.totalConocido.toString(),
                Icons.inventory_2,
                TemaAplicacion.verdePrincipal,
              ),
              _construirTarjetaContador(
                'Revisados',
                est.revisados.toString(),
                Icons.check_circle,
                Colors.green,
              ),
              _construirTarjetaContador(
                'Pendientes',
                est.pendientes.toString(),
                Icons.pending_actions,
                est.pendientes > 0 ? TemaAplicacion.dorado : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Register section
          Text(
            'Registrar Elemento',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CampoSeguro(
                  etiqueta: 'Código del Bien (Ej: BIE-001)',
                  controlador: _controladorManual,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: cargando ? null : _registrarManual,
                  child: const Icon(Icons.send),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Scanner Button
          BotonPrincipal(
            etiqueta: '📷 Escanear con Cámara',
            alPresionar: _abrirCamaraScanner,
            estaDeshabilitado: cargando,
          ),
          const SizedBox(height: 24),

          // Codes history list
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bienes Confirmados (${est.revisados})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: TemaAplicacion.fondoCodigo,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: TemaAplicacion.borde),
            ),
            child: est.codigosConfirmados.isEmpty
                ? const Center(
                    child: Text(
                      'No hay bienes escaneados en esta sesión.',
                      style: TextStyle(
                        fontSize: 12,
                        color: TemaAplicacion.textoSecundario,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: est.codigosConfirmados.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final item = est.codigosConfirmados
                          .toList()
                          .reversed
                          .elementAt(idx);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.check, color: Colors.green),
                        title: Text(
                          item,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 32),

          // Finish Auditoria Button
          BotonPrincipal(
            etiqueta: '🏁 Finalizar Auditoría',
            alPresionar: _confirmarFinalizacion,
            estaDeshabilitado: cargando,
            esBotonSecundario: true,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _construirTarjetaContador(
    String etiqueta,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              valor,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              etiqueta,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
