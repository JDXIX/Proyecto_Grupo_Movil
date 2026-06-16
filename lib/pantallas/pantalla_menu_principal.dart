import 'package:flutter/material.dart';
import '../servicios/servicio_autenticacion_simulado.dart';
import '../servicios/servicio_inventario_simulado.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import 'pantalla_login.dart';
import 'pantalla_buscar_bien.dart';
import 'pantalla_escaner_simulado.dart';
import 'pantalla_evidencias_seguridad.dart';

class PantallaMenuPrincipal extends StatefulWidget {
  const PantallaMenuPrincipal({Key? key}) : super(key: key);

  @override
  State<PantallaMenuPrincipal> createState() => _PantallaMenuPrincipalState();
}

class _PantallaMenuPrincipalState extends State<PantallaMenuPrincipal> {
  final _servicioAuth = ServicioAutenticacionSimulado();
  final _servicioInventario = ServicioInventarioSimulado();

  @override
  Widget build(BuildContext context) {
    var usuarioActual = _servicioAuth.obtenerUsuarioActual();

    if (usuarioActual == null) {
      return PantallaLogin();
    }

    int totalBienes = _servicioInventario.obtenerTotalBienes();
    int totalRevisados = _servicioInventario.obtenerTotalRevisados();
    int totalPendientes = _servicioInventario.obtenerTotalPendientes();

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Menú Principal'),
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Información del usuario
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenido',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        SizedBox(height: 8),
                        Text(
                          usuarioActual.nombre,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Rol: ${usuarioActual.rol}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: TemaAplicacion.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Estadísticas de revisión
                Text(
                  'Estadísticas de Revisión',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  childAspectRatio: 1.2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    _construirTarjetaEstadistica(
                      context,
                      'Total',
                      totalBienes.toString(),
                      Icons.inventory_2,
                      TemaAplicacion.verdePrincipal,
                    ),
                    _construirTarjetaEstadistica(
                      context,
                      'Revisados',
                      totalRevisados.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                    _construirTarjetaEstadistica(
                      context,
                      'Pendientes',
                      totalPendientes.toString(),
                      Icons.pending_actions,
                      TemaAplicacion.dorado,
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // Información del prototipo
                Card(
                  color: Color(0xFFaa3bff).withOpacity(0.1),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: TemaAplicacion.accentoMorado,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Prototipo móvil con validación segura de entradas, datos sintéticos y control de revisión duplicada.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24),

                // Botones de acción
                Text('Opciones', style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 12),
                BotonPrincipal(
                  etiqueta: '🔍 Buscar Bien por Código',
                  alPresionar: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => PantallaBuscarBien()),
                    );
                  },
                ),
                SizedBox(height: 12),
                BotonPrincipal(
                  etiqueta: '📱 Escaneo Simulado',
                  alPresionar: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PantallaEscanerSimulado(),
                      ),
                    );
                  },
                ),
                SizedBox(height: 12),
                BotonPrincipal(
                  etiqueta: '🔐 Evidencias de Seguridad',
                  alPresionar: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PantallaEvidenciasSeguridad(),
                      ),
                    );
                  },
                ),
                SizedBox(height: 12),
                BotonPrincipal(
                  etiqueta: '🚪 Cerrar Sesión',
                  alPresionar: () {
                    _servicioAuth.cerrarSesion();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => PantallaLogin()),
                      (route) => false,
                    );
                  },
                  esBotonSecundario: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirTarjetaEstadistica(
    BuildContext context,
    String etiqueta,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: color, size: 24),
            SizedBox(height: 8),
            Text(
              valor,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: color),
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
