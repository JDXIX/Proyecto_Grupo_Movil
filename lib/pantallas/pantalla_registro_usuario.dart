import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../servicios/servicio_autenticacion_api.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../widgets/boton_principal.dart';
import '../widgets/campo_seguro.dart';
import '../tema/tema_aplicacion.dart';

class PantallaRegistroUsuario extends StatefulWidget {
  const PantallaRegistroUsuario({Key? key}) : super(key: key);

  @override
  State<PantallaRegistroUsuario> createState() =>
      _PantallaRegistroUsuarioState();
}

class _PantallaRegistroUsuarioState extends State<PantallaRegistroUsuario> {
  final _formKey = GlobalKey<FormState>();
  final _controladorCedula = TextEditingController();
  final _controladorNombre = TextEditingController();
  final _controladorEmail = TextEditingController();
  final _controladorPassword = TextEditingController();
  final _controladorConfirmPassword = TextEditingController();

  bool _cargando = false;
  String? _errorGeneral;
  String? _mensajeExito;

  @override
  void dispose() {
    _controladorCedula.dispose();
    _controladorNombre.dispose();
    _controladorEmail.dispose();
    _controladorPassword.dispose();
    _controladorConfirmPassword.dispose();
    super.dispose();
  }

  void _intentarRegistro() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _cargando = true;
      _errorGeneral = null;
      _mensajeExito = null;
    });

    final authApi = Provider.of<ServicioAutenticacionApi>(
      context,
      listen: false,
    );

    // Sanitizar
    final cedula = _controladorCedula.text.trim();
    final nombre = SanitizadorEntrada.limpiarTextoBasico(
      _controladorNombre.text,
    );
    final email = _controladorEmail.text.trim().toLowerCase();
    final password = _controladorPassword.text;

    final resultado = await authApi.registrar(
      cedula: cedula,
      nombre: nombre,
      email: email,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      _cargando = false;
    });

    if (resultado.exito) {
      setState(() {
        _mensajeExito = resultado.datos ?? 'Cuenta creada con éxito.';
      });
      // Limpiar campos
      _controladorCedula.clear();
      _controladorNombre.clear();
      _controladorEmail.clear();
      _controladorPassword.clear();
      _controladorConfirmPassword.clear();

      // Regresar al login tras una breve pausa
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    } else {
      setState(() {
        _errorGeneral = resultado.mensajeSeguro;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Usuario')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_add_outlined,
                    size: 64,
                    color: TemaAplicacion.verdePrincipal,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Crear Nueva Cuenta',
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Complete el formulario para registrarse en el sistema.',
                    style: TextStyle(
                      color: TemaAplicacion.textoSecundario,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Mensaje de éxito
                  if (_mensajeExito != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _mensajeExito!,
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  // Mensaje de error general
                  if (_errorGeneral != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: double.infinity,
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
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  // Campo Cédula
                  CampoSeguro(
                    etiqueta: 'Cédula de Identidad',
                    controlador: _controladorCedula,
                    tipoEntrada: TextInputType.number,
                    textoAyuda: '10 dígitos (Algoritmo Módulo 10)',
                    validador: (val) {
                      final res = ValidadoresSeguridad.validarCedula(val ?? '');
                      return res.esValido ? null : res.mensaje;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo Nombre Completo
                  CampoSeguro(
                    etiqueta: 'Nombre Completo',
                    controlador: _controladorNombre,
                    textoAyuda: 'Nombre y apellido',
                    validador: (val) {
                      final res = ValidadoresSeguridad.validarNombreUsuario(
                        val ?? '',
                      );
                      return res.esValido ? null : res.mensaje;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo Correo
                  CampoSeguro(
                    etiqueta: 'Correo Electrónico',
                    controlador: _controladorEmail,
                    tipoEntrada: TextInputType.emailAddress,
                    textoAyuda: 'usuario@correo.com',
                    validador: (val) {
                      final res = ValidadoresSeguridad.validarEmail(val ?? '');
                      return res.esValido ? null : res.mensaje;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo Contraseña
                  CampoSeguro(
                    etiqueta: 'Contraseña',
                    controlador: _controladorPassword,
                    esContrasena: true,
                    textoAyuda:
                        'Min. 8 caracteres, 1 mayúscula, 1 número y 1 especial',
                    validador: (val) {
                      final res = ValidadoresSeguridad.validarContrasena(
                        val ?? '',
                      );
                      return res.esValido ? null : res.mensaje;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo Confirmar Contraseña
                  CampoSeguro(
                    etiqueta: 'Confirmar Contraseña',
                    controlador: _controladorConfirmPassword,
                    esContrasena: true,
                    validador: (val) {
                      if (val != _controladorPassword.text) {
                        return 'Las contraseñas no coinciden.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Botón Registrar
                  BotonPrincipal(
                    etiqueta: _cargando ? 'Registrando...' : 'Registrar',
                    alPresionar: _intentarRegistro,
                    estaDeshabilitado: _cargando,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
