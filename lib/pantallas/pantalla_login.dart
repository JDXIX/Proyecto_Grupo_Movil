import 'package:flutter/material.dart';
import '../utilidades/validadores_seguridad.dart';
import '../utilidades/sanitizador_entrada.dart';
import '../modelos/resultado_validacion.dart';
import '../servicios/servicio_autenticacion_simulado.dart';
import '../widgets/campo_seguro.dart';
import '../widgets/boton_principal.dart';
import '../tema/tema_aplicacion.dart';
import 'pantalla_menu_principal.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({Key? key}) : super(key: key);

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _formKey = GlobalKey<FormState>();
  final _controladorUsuario = TextEditingController();
  final _controladorContrasena = TextEditingController();
  bool _cargando = false;
  String? _errorGeneral;

  final _servicioAuth = ServicioAutenticacionSimulado();

  @override
  void dispose() {
    _controladorUsuario.dispose();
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

    // Pequeña pausa para simular procesamiento
    await Future.delayed(Duration(milliseconds: 500));

    // Sanitizar entradas
    String usuario = SanitizadorEntrada.limpiarUsuario(
      _controladorUsuario.text,
    );
    String contrasena = SanitizadorEntrada.limpiarContrasena(
      _controladorContrasena.text,
    );

    // Intentar autenticación
    bool autenticado = _servicioAuth.iniciarSesion(usuario, contrasena);

    if (!mounted) return;

    setState(() {
      _cargando = false;
    });

    if (autenticado) {
      // Navegar al menú principal
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => PantallaMenuPrincipal()),
        (route) => false,
      );
    } else {
      // Mostrar mensaje seguro (no revela si es usuario o contraseña)
      setState(() {
        _errorGeneral = ValidadoresSeguridad.obtenerMensajeSeguro(
          'contrasenaIncorrecta',
        );
      });
    }
  }

  String? _validarUsuario(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'El usuario es requerido.';
    }

    ResultadoValidacion resultado = ValidadoresSeguridad.validarUsuario(valor);
    return resultado.esValido ? null : resultado.mensaje;
  }

  String? _validarContrasena(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'La contraseña es requerida.';
    }

    ResultadoValidacion resultado = ValidadoresSeguridad.validarContrasena(
      valor,
    );
    return resultado.esValido ? null : resultado.mensaje;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Iniciar Sesión'), elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo/Título
                  Icon(
                    Icons.inventory_2,
                    size: 64,
                    color: TemaAplicacion.verdePrincipal,
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Sistema de Gestión de Inventario',
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Módulo Móvil de Revisión',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: TemaAplicacion.textoSecundario,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32),

                  // Mensaje de error general
                  if (_errorGeneral != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: TemaAplicacion.rojo.withOpacity(0.1),
                          border: Border.all(color: TemaAplicacion.rojo),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _errorGeneral!,
                          style: TextStyle(
                            color: TemaAplicacion.rojo,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),

                  // Campo Usuario
                  CampoSeguro(
                    etiqueta: 'Usuario',
                    controlador: _controladorUsuario,
                    validador: _validarUsuario,
                    textoAyuda: 'Entre 4 y 20 caracteres',
                  ),
                  SizedBox(height: 16),

                  // Campo Contraseña
                  CampoSeguro(
                    etiqueta: 'Contraseña',
                    controlador: _controladorContrasena,
                    esContrasena: true,
                    validador: _validarContrasena,
                    textoAyuda: 'Mínimo 6 caracteres',
                  ),
                  SizedBox(height: 24),

                  // Botón Ingresar
                  BotonPrincipal(
                    etiqueta: _cargando ? 'Ingresando...' : 'Ingresar',
                    alPresionar: _intentarIngresar,
                    estaDeshabilitado: _cargando,
                  ),
                  SizedBox(height: 24),

                  // Información de credenciales de prueba
                  Card(
                    color: TemaAplicacion.fondoCodigo,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Credenciales de Prueba:',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Usuario: jordy',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            'Contraseña: Movil2026',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
