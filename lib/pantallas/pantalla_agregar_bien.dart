import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import '../modelos/elemento.dart';
import '../servicios/servicio_elementos_api.dart';
import '../servicios/servicio_imagenes_api.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';
import 'pantalla_escaner.dart';

class PantallaAgregarBien extends StatefulWidget {
  const PantallaAgregarBien({Key? key}) : super(key: key);

  @override
  State<PantallaAgregarBien> createState() => _PantallaAgregarBienState();
}

class _PantallaAgregarBienState extends State<PantallaAgregarBien> {
  final _formKey = GlobalKey<FormState>();
  final _controladorCodigo = TextEditingController();
  final _controladorNombre = TextEditingController();
  final _controladorSerie = TextEditingController();
  final _controladorModelo = TextEditingController();
  final _controladorMarca = TextEditingController();
  final _controladorUbicacion = TextEditingController();

  File? _imagenSeleccionada;
  bool _cargando = false;
  String? _errorGeneral;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _controladorCodigo.dispose();
    _controladorNombre.dispose();
    _controladorSerie.dispose();
    _controladorModelo.dispose();
    _controladorMarca.dispose();
    _controladorUbicacion.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen(ImageSource fuente) async {
    try {
      final XFile? imagen = await _picker.pickImage(
        source: fuente,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (imagen != null) {
        final archivo = File(imagen.path);

        // Convertir cualquier imagen tomada o seleccionada a JPG
        final datosImagen = await archivo.readAsBytes();
        final imagenDecodificada = img.decodeImage(datosImagen);
        if (imagenDecodificada == null) {
          _mostrarMensaje(
            'No se pudo procesar la imagen. Intente nuevamente.',
            esError: true,
          );
          return;
        }

        final imagenConvertida = img.encodeJpg(imagenDecodificada, quality: 85);
        final rutaFinal = archivo.path.replaceAll(
          RegExp(r'\.(jpg|jpeg|png)\$', caseSensitive: false),
          '.jpg',
        );
        final rutaArchivoFinal = rutaFinal.endsWith('.jpg')
            ? rutaFinal
            : '$rutaFinal.jpg';
        final archivoConvertido = await File(
          rutaArchivoFinal,
        ).writeAsBytes(imagenConvertida);

        if (archivoConvertido.lengthSync() > 5 * 1024 * 1024) {
          _mostrarMensaje(
            'La imagen es demasiado grande. El límite es 5MB.',
            esError: true,
          );
          return;
        }

        setState(() {
          _imagenSeleccionada = archivoConvertido;
        });
      }
    } catch (_) {
      _mostrarMensaje('Error al seleccionar imagen.', esError: true);
    }
  }

  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () {
                Navigator.of(ctx).pop();
                _seleccionarImagen(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
              onTap: () {
                Navigator.of(ctx).pop();
                _seleccionarImagen(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _guardarBien() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _cargando = true;
      _errorGeneral = null;
    });

    final elementosApi = Provider.of<ServicioElementosApi>(
      context,
      listen: false,
    );
    final imagenesApi = Provider.of<ServicioImagenesApi>(
      context,
      listen: false,
    );

    String? idImagenCargada;

    // 1. Subir la imagen si se seleccionó una
    if (_imagenSeleccionada != null) {
      final ruta = _imagenSeleccionada!.path;
      final nombre = _imagenSeleccionada!.path.split('/').last;
      final mime = lookupMimeType(ruta) ?? 'image/jpeg';

      final resultadoImagen = await imagenesApi.subirImagen(ruta, nombre, mime);

      if (!resultadoImagen.exito) {
        setState(() {
          _cargando = false;
          _errorGeneral =
              'Error al subir imagen: ${resultadoImagen.mensajeSeguro}';
        });
        return;
      }
      idImagenCargada = resultadoImagen.datos;
    }

    // 2. Crear el elemento en el backend
    final codigoSanitizado = SanitizadorEntrada.normalizarCodigo(
      _controladorCodigo.text,
    );
    final nombreSanitizado = SanitizadorEntrada.limpiarTextoBasico(
      _controladorNombre.text,
    );

    final nuevoElemento = Elemento(
      id: '', // Se genera en el backend
      codigoBien: codigoSanitizado,
      nombreBien: nombreSanitizado,
      serie: _controladorSerie.text.trim().isEmpty
          ? null
          : _controladorSerie.text.trim(),
      modelo: _controladorModelo.text.trim().isEmpty
          ? null
          : _controladorModelo.text.trim(),
      marcaRazaOtros: _controladorMarca.text.trim().isEmpty
          ? null
          : _controladorMarca.text.trim(),
      ubicacion: _controladorUbicacion.text.trim().isEmpty
          ? null
          : _controladorUbicacion.text.trim(),
      rutaImagen: idImagenCargada,
      usuarioIdPropietario: '', // El backend la asignará al creador
    );

    final resultadoElemento = await elementosApi.crearElemento(nuevoElemento);

    if (!mounted) return;

    setState(() {
      _cargando = false;
    });

    if (resultadoElemento.exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bien agregado exitosamente.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _errorGeneral = resultadoElemento.mensajeSeguro;
      });
    }
  }

  Future<void> _abrirEscaneo() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaEscaner(
          alDetectarCodigo: (codigo) async {
            _controladorCodigo.text = codigo;
            if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  void _mostrarMensaje(String msg, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: esError ? TemaAplicacion.rojo : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar Nuevo Bien')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Banner
                Card(
                  color: TemaAplicacion.verdePrincipal.withOpacity(0.05),
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: TemaAplicacion.verdePrincipal,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'El bien será asignado automáticamente al administrador autenticado como responsable/propietario.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: TemaAplicacion.verdePrincipal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Error General
                if (_errorGeneral != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: TemaAplicacion.rojo.withOpacity(0.1),
                        border: Border.all(color: TemaAplicacion.rojo),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _errorGeneral!,
                        style: const TextStyle(
                          color: TemaAplicacion.rojo,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),

                // Image picker visual box
                Center(
                  child: GestureDetector(
                    onTap: _cargando ? null : _mostrarOpcionesImagen,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: TemaAplicacion.fondoCodigo,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: TemaAplicacion.borde),
                      ),
                      child: _imagenSeleccionada == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 40,
                                  color: TemaAplicacion.textoSecundario,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Añadir Foto',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: TemaAplicacion.textoSecundario,
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _imagenSeleccionada!,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Formatos permitidos: JPG o PNG.',
                    style: TextStyle(
                      fontSize: 12,
                      color: TemaAplicacion.textoSecundario,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Codigo
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CampoSeguro(
                        etiqueta: 'Código del Bien *',
                        controlador: _controladorCodigo,
                        textoAyuda: 'Formato: XXX-### (3-20 caracteres)',
                        validador: (val) {
                          final res = ValidadoresSeguridad.validarCodigoBien(
                            val ?? '',
                          );
                          return res.esValido ? null : res.mensaje;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TemaAplicacion.verdePrincipal,
                        minimumSize: const Size(48, 56),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: _cargando ? null : _abrirEscaneo,
                      child: const Icon(Icons.qr_code_scanner),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Nombre
                CampoSeguro(
                  etiqueta: 'Nombre del Bien *',
                  controlador: _controladorNombre,
                  validador: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'El nombre es obligatorio.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Serie
                CampoSeguro(etiqueta: 'Serie', controlador: _controladorSerie),
                const SizedBox(height: 16),

                // Modelo
                CampoSeguro(
                  etiqueta: 'Modelo',
                  controlador: _controladorModelo,
                ),
                const SizedBox(height: 16),

                // Marca, raza u otros
                CampoSeguro(
                  etiqueta: 'Marca / Raza / Otros',
                  controlador: _controladorMarca,
                ),
                const SizedBox(height: 16),

                // Ubicacion
                CampoSeguro(
                  etiqueta: 'Ubicación',
                  controlador: _controladorUbicacion,
                ),
                const SizedBox(height: 28),

                BotonPrincipal(
                  etiqueta: _cargando ? 'Guardando...' : '💾 Guardar Elemento',
                  alPresionar: _guardarBien,
                  estaDeshabilitado: _cargando,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
