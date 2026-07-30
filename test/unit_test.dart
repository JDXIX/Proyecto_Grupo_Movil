import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:grupo_movil/utilidades/sanitizador_entrada.dart';
import 'package:grupo_movil/utilidades/validadores_seguridad.dart';
import 'package:grupo_movil/utilidades/validador_cedula.dart';
import 'package:grupo_movil/utilidades/constructor_url_imagen.dart';
import 'package:grupo_movil/modelos/elemento.dart';
import 'package:grupo_movil/modelos/usuario.dart';
import 'package:grupo_movil/modelos/revision.dart';
import 'package:grupo_movil/modelos/estado_revision_local.dart';
import 'package:grupo_movil/modelos/resultado_api.dart';
import 'package:grupo_movil/configuracion/configuracion_api.dart';
import 'package:grupo_movil/servicios/cliente_api.dart';
import 'package:grupo_movil/servicios/almacenamiento_sesion.dart';

void main() {
  group('SanitizadorEntrada Tests', () {
    test('limpiarTextoBasico removes whitespace', () {
      expect(
        SanitizadorEntrada.limpiarTextoBasico('  Hola Mundo  '),
        'Hola Mundo',
      );
    });

    test('normalizarCodigo trims and uppercases', () {
      expect(SanitizadorEntrada.normalizarCodigo('  bie-001  '), 'BIE-001');
    });
  });

  group('ValidadorCedula Tests', () {
    test('Validates correct Ecuadorian Cédula', () {
      // 1713340082 is a valid Ecuadorian Cédula
      expect(ValidadorCedula.validar('1713340082'), true);
      // Incorrect check digit
      expect(ValidadorCedula.validar('1713340083'), false);
      // Empty/invalid length
      expect(ValidadorCedula.validar(''), false);
      expect(ValidadorCedula.validar('123'), false);
    });
  });

  group('ValidadoresSeguridad Tests', () {
    test('validarCodigoBien regex checks', () {
      // Valid codes
      expect(ValidadoresSeguridad.validarCodigoBien('BIE-001').esValido, true);
      expect(ValidadoresSeguridad.validarCodigoBien('LAP-100').esValido, true);
      expect(ValidadoresSeguridad.validarCodigoBien('MON-9').esValido, true);

      // Invalid format or malicious input
      expect(ValidadoresSeguridad.validarCodigoBien('B').esValido, false);
      expect(
        ValidadoresSeguridad.validarCodigoBien('BIE-001 OR 1=1').esValido,
        false,
      );
      expect(
        ValidadoresSeguridad.validarCodigoBien(
          "<script>alert(1)</script>",
        ).esValido,
        false,
      );
    });

    test('validarEmail regex checks', () {
      expect(
        ValidadoresSeguridad.validarEmail('test@espe.edu.ec').esValido,
        true,
      );
      expect(
        ValidadoresSeguridad.validarEmail('invalid-email').esValido,
        false,
      );
    });

    test('validarContrasena strength checks', () {
      // Requires min 8 chars, 1 uppercase, 1 digit, 1 special character
      expect(
        ValidadoresSeguridad.validarContrasena('ClaveSegura1#').esValido,
        true,
      );
      expect(
        ValidadoresSeguridad.validarContrasena('clave1').esValido,
        false,
      ); // too short
      expect(
        ValidadoresSeguridad.validarContrasena('clavesegura1').esValido,
        false,
      ); // no uppercase
    });

    test('esEntradaSospechosa detects injections', () {
      expect(
        ValidadoresSeguridad.esEntradaSospechosa("DROP TABLE Usuarios"),
        true,
      );
      expect(ValidadoresSeguridad.esEntradaSospechosa("' OR 1=1"), true);
      expect(ValidadoresSeguridad.esEntradaSospechosa("<script>"), true);
      expect(ValidadoresSeguridad.esEntradaSospechosa("BIE-001"), false);
    });
  });

  group('ConstructorUrlImagen Tests', () {
    test('Resolves UUID to full URL', () {
      const urlBase = 'http://192.168.1.50:5051';
      const uuid = 'a3b4c5d6-e7f8-9012-3456-7890abcdef12';
      expect(
        ConstructorUrlImagen.obtenerUrl(urlBase, uuid),
        '$urlBase/api/imagenes/$uuid',
      );
    });

    test('Respects absolute URLs', () {
      const url = 'https://espe.edu.ec/logo.png';
      expect(ConstructorUrlImagen.obtenerUrl('http://localhost', url), url);
    });
  });

  group('JSON Model parsing', () {
    test('Elemento fromJson tolerates missing fields', () {
      final json = {
        'id': 'guid-123',
        'codigoBien': 'BIE-001',
        'nombreBien': 'Teclado',
        'usuarioIdPropietario': 'guid-owner',
      };
      final el = Elemento.fromJson(json);
      expect(el.id, 'guid-123');
      expect(el.codigoBien, 'BIE-001');
      expect(el.nombreBien, 'Teclado');
      expect(el.serie, null);
    });

    test('Usuario fromJson parsing', () {
      final json = {
        'id': 'guid-u1',
        'cedula': '1713340082',
        'nombre': 'Jordy',
        'email': 'jordy@correo.com',
        'rol': 'Admin',
      };
      final u = Usuario.fromJson(json);
      expect(u.id, 'guid-u1');
      expect(u.esAdmin, true);
    });
  });

  group('EstadoRevisionLocal counters', () {
    test('Correctly computes pendings', () {
      final estado = EstadoRevisionLocal(
        usuarioId: 'u1',
        revisionId: 'r1',
        codigosConfirmados: {'BIE-001', 'BIE-002'},
        totalConocido: 10,
        fechaActualizacion: DateTime.now(),
      );
      expect(estado.revisados, 2);
      expect(estado.pendientes, 8);
    });

    test('Prevents negative pendings', () {
      final estado = EstadoRevisionLocal(
        usuarioId: 'u1',
        revisionId: 'r1',
        codigosConfirmados: {'BIE-001', 'BIE-002', 'BIE-003'},
        totalConocido: 2,
        fechaActualizacion: DateTime.now(),
      );
      expect(estado.pendientes, 0);
    });
  });

  group('ClienteApi Mocked HTTP Responses', () {
    test('Processes successful JSON and empty responses', () async {
      final mockHttpClient = MockClient((request) async {
        if (request.url.path == '/api/health') {
          return http.Response(jsonEncode({'status': 'Running'}), 200);
        }
        if (request.url.path == '/api/empty') {
          return http.Response('', 200);
        }
        return http.Response('Not Found', 404);
      });

      final config = ConfiguracionApi();
      config.inicializar('http://127.0.0.1:5051');

      final api = ClienteApi(
        almacenamientoSesion: AlmacenamientoSesion(),
        configuracion: config,
        httpClient: mockHttpClient,
      );

      final resHealth = await api.get(
        '/api/health',
        parser: (json) => json['status'].toString(),
        requiereAuth: false,
      );
      expect(resHealth.exito, true);
      expect(resHealth.datos, 'Running');

      final resEmpty = await api.get('/api/empty', requiereAuth: false);
      expect(resEmpty.exito, true);
    });

    test('Maps HTTP codes correctly: 401, 403, 404, 409, 429', () async {
      int requestCount = 0;
      final mockHttpClient = MockClient((request) async {
        requestCount++;
        switch (requestCount) {
          case 1:
            return http.Response('Expired', 401);
          case 2:
            return http.Response('Forbidden', 403);
          case 3:
            return http.Response('Not Found', 404);
          case 4:
            return http.Response(jsonEncode({'mensaje': 'Conflicto'}), 409);
          case 5:
            return http.Response(jsonEncode({'mensaje': 'Bloqueado'}), 429);
          default:
            return http.Response('Server error', 500);
        }
      });

      final config = ConfiguracionApi();
      config.inicializar('http://127.0.0.1:5051');

      final api = ClienteApi(
        almacenamientoSesion: AlmacenamientoSesion(),
        configuracion: config,
        httpClient: mockHttpClient,
      );

      final r401 = await api.get('/api/test', requiereAuth: false);
      expect(r401.exito, false);
      expect(r401.sesionExpirada, true);

      final r403 = await api.get('/api/test', requiereAuth: false);
      expect(r403.exito, false);
      expect(r403.codigoHttp, 403);

      final r404 = await api.get('/api/test', requiereAuth: false);
      expect(r404.exito, false);
      expect(r404.noEncontrado, true);

      final r409 = await api.post('/api/test', requiereAuth: false);
      expect(r409.exito, false);
      expect(r409.conflicto, true);
      expect(r409.mensajeSeguro, 'Conflicto');

      final r429 = await api.get('/api/test', requiereAuth: false);
      expect(r429.exito, false);
      expect(r429.codigoHttp, 429);
      expect(r429.mensajeSeguro, 'Bloqueado');
    });
  });
}
