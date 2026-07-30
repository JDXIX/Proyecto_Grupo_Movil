import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/elemento.dart';
import '../servicios/cliente_api.dart';
import '../servicios/servicio_usuarios_api.dart';
import '../widgets/visor_imagen_bien.dart';
import '../tema/tema_aplicacion.dart';

class PantallaDetalleBien extends StatefulWidget {
  final Elemento elemento;

  const PantallaDetalleBien({Key? key, required this.elemento})
    : super(key: key);

  @override
  State<PantallaDetalleBien> createState() => _PantallaDetalleBienState();
}

class _PantallaDetalleBienState extends State<PantallaDetalleBien> {
  String _nombreResponsable = 'Cargando custodio...';

  @override
  void initState() {
    super.initState();
    _resolverResponsable();
  }

  void _resolverResponsable() async {
    final usuariosApi = Provider.of<ServicioUsuariosApi>(
      context,
      listen: false,
    );
    final nombre = await usuariosApi.obtenerNombrePropietario(
      widget.elemento.usuarioIdPropietario,
    );

    if (mounted) {
      setState(() {
        _nombreResponsable = nombre;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clienteApi = Provider.of<ClienteApi>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Bien')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Visor de Imagen
              VisorImagenBien(
                rutaImagen:
                    widget.elemento.RutaImagen ?? widget.elemento.rutaImagen,
                clienteApi: clienteApi,
                alto: 220,
              ),
              const SizedBox(height: 20),

              // Información general
              Text(
                widget.elemento.nombreBien,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Código del Bien: ${widget.elemento.codigoBien}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: TemaAplicacion.verdePrincipal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(height: 32),

              _construirFila(context, 'Serie:', widget.elemento.serie ?? 'N/A'),
              _construirFila(
                context,
                'Modelo:',
                widget.elemento.modelo ?? 'N/A',
              ),
              _construirFila(
                context,
                'Marca/Raza/Otros:',
                widget.elemento.marcaRazaOtros ?? 'N/A',
              ),
              _construirFila(
                context,
                'Ubicación:',
                widget.elemento.ubicacion ?? 'N/A',
              ),
              _construirFila(
                context,
                'Responsable/Custodio:',
                _nombreResponsable,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFila(BuildContext context, String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              etiqueta,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: TemaAplicacion.textoSecundario,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              valor,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
