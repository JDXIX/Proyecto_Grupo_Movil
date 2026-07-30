import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:grupo_movil/main.dart';
import 'package:grupo_movil/configuracion/configuracion_api.dart';
import 'package:grupo_movil/servicios/almacenamiento_sesion.dart';
import 'package:grupo_movil/servicios/cliente_api.dart';
import 'package:grupo_movil/servicios/servicio_autenticacion_api.dart';
import 'package:grupo_movil/servicios/servicio_elementos_api.dart';
import 'package:grupo_movil/servicios/servicio_usuarios_api.dart';
import 'package:grupo_movil/servicios/servicio_imagenes_api.dart';
import 'package:grupo_movil/servicios/servicio_revisiones_api.dart';

void main() {
  testWidgets('Aplicación inicia mostrando pantalla de login', (
    WidgetTester tester,
  ) async {
    final configApi = ConfiguracionApi();
    configApi.inicializar(null);

    final storage = AlmacenamientoSesion();
    final client = ClienteApi(
      almacenamientoSesion: storage,
      configuracion: configApi,
    );

    final auth = ServicioAutenticacionApi(
      clienteApi: client,
      almacenamientoSesion: storage,
    );

    final elApi = ServicioElementosApi(clienteApi: client);
    final usrApi = ServicioUsuariosApi(clienteApi: client);
    final imgApi = ServicioImagenesApi(clienteApi: client);
    final revApi = ServicioRevisionesApi(
      clienteApi: client,
      elementosApi: elApi,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ConfiguracionApi>.value(value: configApi),
          Provider<AlmacenamientoSesion>.value(value: storage),
          Provider<ClienteApi>.value(value: client),
          ChangeNotifierProvider<ServicioAutenticacionApi>.value(value: auth),
          Provider<ServicioElementosApi>.value(value: elApi),
          Provider<ServicioUsuariosApi>.value(value: usrApi),
          Provider<ServicioImagenesApi>.value(value: imgApi),
          ChangeNotifierProvider<ServicioRevisionesApi>.value(value: revApi),
        ],
        child: const AplicacionInventario(),
      ),
    );

    // Permitir inicialización de la sesión
    await tester.pumpAndSettle();

    // Debe mostrar la pantalla de login con el título
    expect(find.text('Iniciar Sesión'), findsWidgets);
    expect(find.text('Sistema de Gestión de Inventario'), findsOneWidget);
  });
}
