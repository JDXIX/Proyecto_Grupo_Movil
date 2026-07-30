import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../configuracion/configuracion_api.dart';
import '../servicios/servicio_autenticacion_api.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../widgets/campo_seguro.dart';
import '../widgets/boton_principal.dart';
import '../tema/tema_aplicacion.dart';
import 'pantalla_menu_principal.dart';
import 'pantalla_configuracion_servidor.dart';
import 'pantalla_registro_usuario.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({Key? key}) : super(key: key);

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _formKey = GlobalKey<FormState>();
  final _controladorEmail = TextEditingController();
  final _controladorContrasena = TextEditingController();
  bool _cargando = false;
  String? _errorGeneral;

  @override
  void dispose() {
    _controladorEmail.dispose();
    _controladorContrasena.dispose();
    super.dispose();
  }

  void _intentarIngresar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _cargando = true;
      _errorGeneral = null;
    });

    final authApi = Provider.of<ServicioAutenticacionApi>(
      context,
      listen: false,
    );

    // Sanitizar
    final email = _controladorEmail.text.trim().toLowerCase();
    final password = _controladorContrasena.text;

    final resultado = await authApi.iniciarSesion(
      email: email,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      _cargando = false;
    });

    if (resultado.exito) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PantallaMenuPrincipal()),
        (route) => false,
      );
    } else {
      setState(() {
        _errorGeneral = resultado.mensajeSeguro;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final configApi = Provider.of<ConfiguracionApi>(context);
    final tieneServidor = configApi.tieneUrl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Sesión'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PantallaConfiguracionServidor(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo ESPE placeholder or image if exists
                  _construirLogoEspe(),
                  const SizedBox(height: 16),
                  Text(
                    'Sistema de Gestión de Inventario',
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Módulo Móvil de Auditoría',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: TemaAplicacion.textoSecundario,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // Si no está configurada la URL base del servidor
                  if (!tieneServidor)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: TemaAplicacion.rojo.withOpacity(0.1),
                          border: Border.all(color: TemaAplicacion.rojo),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Debe configurar el servidor antes de ingresar.',
                              style: TextStyle(
                                color: TemaAplicacion.rojo,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const PantallaConfiguracionServidor(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.settings,
                                size: 16,
                                color: TemaAplicacion.rojo,
                              ),
                              label: const Text(
                                'Configurar Ahora',
                                style: TextStyle(
                                  color: TemaAplicacion.rojo,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Mensaje de error general de login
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
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  // Campo Email
                  CampoSeguro(
                    etiqueta: 'Correo Electrónico',
                    controlador: _controladorEmail,
                    estaDeshabilitado: !tieneServidor || _cargando,
                    tipoEntrada: TextInputType.emailAddress,
                    validador: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'El correo es requerido.';
                      }
                      final res = ValidadoresSeguridad.validarEmail(val);
                      return res.esValido ? null : res.mensaje;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo Contraseña
                  CampoSeguro(
                    etiqueta: 'Contraseña',
                    controlador: _controladorContrasena,
                    esContrasena: true,
                    estaDeshabilitado: !tieneServidor || _cargando,
                    validador: (val) {
                      if (val == null || val.isEmpty) {
                        return 'La contraseña es requerida.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Botón Ingresar
                  BotonPrincipal(
                    etiqueta: _cargando ? 'Ingresando...' : 'Ingresar',
                    alPresionar: _intentarIngresar,
                    estaDeshabilitado: !tieneServidor || _cargando,
                  ),
                  const SizedBox(height: 20),

                  // Link registro
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '¿No tiene una cuenta?',
                        style: TextStyle(
                          color: TemaAplicacion.textoSecundario,
                          fontSize: 13,
                        ),
                      ),
                      TextButton(
                        onPressed: _cargando
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const PantallaRegistroUsuario(),
                                  ),
                                );
                              },
                        child: const Text(
                          'Registrarse',
                          style: TextStyle(
                            color: TemaAplicacion.verdePrincipal,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirLogoEspe() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: TemaAplicacion.verdePrincipal.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: TemaAplicacion.verdePrincipal.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/logo_espe.png',
            height: 60,
            errorBuilder: (context, error, stackTrace) {
              return Column(
                children: [
                  const Icon(
                    Icons.school,
                    size: 48,
                    color: TemaAplicacion.verdePrincipal,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ESPE',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: TemaAplicacion.verdePrincipal,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '[ Coloque logo_espe.png en assets/ ]',
                    style: TextStyle(
                      fontSize: 9,
                      color: TemaAplicacion.textoSecundario,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
