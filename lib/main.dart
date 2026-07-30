import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'configuracion/configuracion_api.dart';
import 'servicios/almacenamiento_configuracion.dart';
import 'servicios/almacenamiento_sesion.dart';
import 'servicios/cliente_api.dart';
import 'servicios/servicio_autenticacion_api.dart';
import 'servicios/servicio_elementos_api.dart';
import 'servicios/servicio_usuarios_api.dart';
import 'servicios/servicio_imagenes_api.dart';
import 'servicios/servicio_revisiones_api.dart';
import 'tema/tema_aplicacion.dart';
import 'pantallas/pantalla_login.dart';
import 'pantallas/pantalla_menu_principal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Cargar Configuración de URL del Servidor
  final configuracionApi = ConfiguracionApi();
  final urlGuardada = await AlmacenamientoConfiguracion.obtenerUrl();
  configuracionApi.inicializar(urlGuardada);

  // 2. Instanciar Almacenamiento Seguro para la Sesión
  const secureStorage = FlutterSecureStorage();
  final almacenamientoSesion = AlmacenamientoSesion(storage: secureStorage);

  // 3. Instanciar Cliente de API Centralizado
  final clienteApi = ClienteApi(
    almacenamientoSesion: almacenamientoSesion,
    configuracion: configuracionApi,
  );

  // 4. Instanciar Servicios de Negocio
  final servicioAuth = ServicioAutenticacionApi(
    clienteApi: clienteApi,
    almacenamientoSesion: almacenamientoSesion,
  );

  final servicioElementos = ServicioElementosApi(clienteApi: clienteApi);
  final servicioUsuarios = ServicioUsuariosApi(clienteApi: clienteApi);
  final servicioImagenes = ServicioImagenesApi(clienteApi: clienteApi);
  final servicioRevisiones = ServicioRevisionesApi(
    clienteApi: clienteApi,
    elementosApi: servicioElementos,
  );

  // 5. Cargar Sesión Existente
  await servicioAuth.cargarSesionInicial();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ConfiguracionApi>.value(value: configuracionApi),
        Provider<AlmacenamientoSesion>.value(value: almacenamientoSesion),
        Provider<ClienteApi>.value(value: clienteApi),
        ChangeNotifierProvider<ServicioAutenticacionApi>.value(
          value: servicioAuth,
        ),
        Provider<ServicioElementosApi>.value(value: servicioElementos),
        Provider<ServicioUsuariosApi>.value(value: servicioUsuarios),
        Provider<ServicioImagenesApi>.value(value: servicioImagenes),
        ChangeNotifierProvider<ServicioRevisionesApi>.value(
          value: servicioRevisiones,
        ),
      ],
      child: const AplicacionInventario(),
    ),
  );
}

class AplicacionInventario extends StatelessWidget {
  const AplicacionInventario({super.key});

  @override
  Widget build(BuildContext context) {
    final authApi = Provider.of<ServicioAutenticacionApi>(context);
    final tieneSesion = authApi.tieneSesion;

    return MaterialApp(
      title: 'Sistema de Gestión de Inventario - Módulo Móvil',
      theme: TemaAplicacion.crearTema(),
      home: tieneSesion ? const PantallaMenuPrincipal() : const PantallaLogin(),
      debugShowCheckedModeBanner: false,
    );
  }
}
