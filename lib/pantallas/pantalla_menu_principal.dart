import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../servicios/servicio_autenticacion_api.dart';
import '../servicios/servicio_elementos_api.dart';
import '../servicios/servicio_revisiones_api.dart';
import '../servicios/servicio_usuarios_api.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import 'pantalla_login.dart';
import 'pantalla_buscar_bien.dart';
import 'pantalla_revision.dart';
import 'pantalla_agregar_bien.dart';
import 'pantalla_configuracion_servidor.dart';

class PantallaMenuPrincipal extends StatefulWidget {
  const PantallaMenuPrincipal({Key? key}) : super(key: key);

  @override
  State<PantallaMenuPrincipal> createState() => _PantallaMenuPrincipalState();
}

class _PantallaMenuPrincipalState extends State<PantallaMenuPrincipal> {
  int _totalElementosCatalogo = 0;
  bool _cargandoTotal = false;

  @override
  void initState() {
    super.initState();
    _cargarTotalElementos();
  }

  Future<void> _cargarTotalElementos() async {
    setState(() {
      _cargandoTotal = true;
    });

    final elementosApi = Provider.of<ServicioElementosApi>(
      context,
      listen: false,
    );
    final resultado = await elementosApi.obtenerElementos();

    if (mounted) {
      setState(() {
        _cargandoTotal = false;
        if (resultado.exito) {
          _totalElementosCatalogo = resultado.datos?.length ?? 0;
        }
      });
    }
  }

  void _cerrarSesion() async {
    final authApi = Provider.of<ServicioAutenticacionApi>(
      context,
      listen: false,
    );
    await authApi.cerrarSesion();

    // Limpiar caché de usuarios
    ServicioUsuariosApi.limpiarCache();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PantallaLogin()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authApi = Provider.of<ServicioAutenticacionApi>(context);
    final sesion = authApi.sesionActual;

    if (sesion == null) {
      return const PantallaLogin();
    }

    final esAdmin = sesion.esAdmin;
    final revisionesApi = Provider.of<ServicioRevisionesApi>(context);
    final estadoRevision = revisionesApi.estadoLocal;

    return PopScope(
      canPop: false, // Bloquea botón atrás de hardware/gestos
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Menú Principal'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Usuario
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: TemaAplicacion.verdePrincipal
                              .withOpacity(0.1),
                          radius: 28,
                          child: const Icon(
                            Icons.person,
                            color: TemaAplicacion.verdePrincipal,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bienvenido',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                sesion.email,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rol: ${sesion.rol}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: TemaAplicacion.textoSecundario,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Resumen Auditoría Físca en Curso
                if (estadoRevision != null) ...[
                  Text(
                    'Auditoría en Curso',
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
                      _construirTarjetaEstadistica(
                        'Total',
                        estadoRevision.totalConocido.toString(),
                        Icons.inventory_2,
                        TemaAplicacion.verdePrincipal,
                      ),
                      _construirTarjetaEstadistica(
                        'Revisados',
                        estadoRevision.revisados.toString(),
                        Icons.check_circle,
                        Colors.green,
                      ),
                      _construirTarjetaEstadistica(
                        'Pendientes',
                        estadoRevision.pendientes.toString(),
                        Icons.pending_actions,
                        TemaAplicacion.dorado,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // Opciones del Menú
                Text(
                  'Operaciones',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                // Consultar bien
                BotonPrincipal(
                  etiqueta: '🔍 Consultar Bien por Código',
                  alPresionar: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PantallaBuscarBien(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Iniciar o continuar revisión
                BotonPrincipal(
                  etiqueta: estadoRevision != null
                      ? '📝 Continuar Auditoría'
                      : '🚀 Iniciar Auditoría',
                  alPresionar: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (_) => const PantallaRevision(),
                          ),
                        )
                        .then((_) {
                          _cargarTotalElementos();
                        });
                  },
                ),
                const SizedBox(height: 12),

                // Agregar Bien (Solo Admin)
                if (esAdmin) ...[
                  BotonPrincipal(
                    etiqueta: '➕ Agregar Bien (Admin)',
                    alPresionar: () {
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (_) => const PantallaAgregarBien(),
                            ),
                          )
                          .then((actualizado) {
                            if (actualizado == true) {
                              _cargarTotalElementos();
                            }
                          });
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                // Configuración servidor
                BotonPrincipal(
                  etiqueta: '⚙ Configurar Conexión Servidor',
                  alPresionar: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PantallaConfiguracionServidor(),
                      ),
                    );
                  },
                  esBotonSecundario: true,
                ),
                const SizedBox(height: 12),

                // Cerrar Sesión
                BotonPrincipal(
                  etiqueta: '🚪 Cerrar Sesión',
                  alPresionar: _cerrarSesion,
                  esBotonSecundario: true,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirTarjetaEstadistica(
    String etiqueta,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              valor,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
