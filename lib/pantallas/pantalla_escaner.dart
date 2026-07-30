import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';

class PantallaEscaner extends StatefulWidget {
  final Function(String) alDetectarCodigo;

  const PantallaEscaner({Key? key, required this.alDetectarCodigo})
    : super(key: key);

  @override
  State<PantallaEscaner> createState() => _PantallaEscanerState();
}

class _PantallaEscanerState extends State<PantallaEscaner> {
  final MobileScannerController _controladorScanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _procesando = false;
  bool _flashEncendido = false;
  final _controladorManual = TextEditingController();

  @override
  void dispose() {
    _controladorScanner.dispose();
    _controladorManual.dispose();
    super.dispose();
  }

  void _procesarCodigo(String rawCodigo) async {
    if (_procesando) return;

    final codigoSanitizado = SanitizadorEntrada.normalizarCodigo(rawCodigo);
    final validacion = ValidadoresSeguridad.validarCodigoBien(codigoSanitizado);

    if (!validacion.esValido) {
      _mostrarMensaje(validacion.mensaje, esError: true);
      return;
    }

    setState(() {
      _procesando = true;
    });

    // Detener escaneo temporalmente
    try {
      await _controladorScanner.stop();
    } catch (_) {}

    // Enviar código de vuelta al callback de la pantalla que lo llamó
    final resultado = await widget.alDetectarCodigo(codigoSanitizado);

    if (!mounted) return;

    setState(() {
      _procesando = false;
    });

    // Reanudar escaneo
    try {
      await _controladorScanner.start();
    } catch (_) {}
  }

  void _enviarManual() {
    final texto = _controladorManual.text.trim();
    if (texto.isEmpty) return;

    _procesarCodigo(texto);
    _controladorManual.clear();
    Navigator.of(context).pop(); // Cerrar diálogo manual
  }

  void _abrirIngresoManual() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ingreso Manual'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ingrese el código del bien manualmente:',
              style: TextStyle(
                fontSize: 13,
                color: TemaAplicacion.textoSecundario,
              ),
            ),
            const SizedBox(height: 12),
            CampoSeguro(
              etiqueta: 'Ej: BIE-001',
              controlador: _controladorManual,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _enviarManual,
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _mostrarMensaje(String msg, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: esError ? TemaAplicacion.rojo : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escanear Código'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_flashEncendido ? Icons.flash_on : Icons.flash_off),
            onPressed: () async {
              try {
                await _controladorScanner.toggleTorch();
                setState(() {
                  _flashEncendido = !_flashEncendido;
                });
              } catch (_) {}
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Scanner visor
          MobileScanner(
            controller: _controladorScanner,
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                final rawValue = barcodes.first.rawValue;
                if (rawValue != null) {
                  _procesarCodigo(rawValue);
                }
              }
            },
            errorBuilder: (context, error, child) {
              return Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_off,
                        color: TemaAplicacion.rojo,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Cámara no disponible',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Error: ${error.errorCode.name}. Compruebe los permisos de la cámara o introduzca el código manualmente.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: TemaAplicacion.textoSecundario,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      BotonPrincipal(
                        etiqueta: 'Ingreso Manual',
                        alPresionar: _abrirIngresoManual,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Overlay frame
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: TemaAplicacion.verdePrincipal,
                  width: 4,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // Top Info
          Positioned(
            top: 20,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Enfoque el código de barras o QR del bien',
                style: TextStyle(color: Colors.white, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // Processing Indicator
          if (_procesando)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: TemaAplicacion.verdePrincipal,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Procesando código...',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Manual input action at bottom
          Positioned(
            bottom: 40,
            left: 32,
            right: 32,
            child: Column(
              children: [
                BotonPrincipal(
                  etiqueta: '✍ Ingreso Manual',
                  alPresionar: _abrirIngresoManual,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
