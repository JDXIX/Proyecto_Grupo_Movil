import 'package:flutter/material.dart';
import '../tema/tema_aplicacion.dart';
import '../widgets/tarjeta_seguridad.dart';

class PantallaEvidenciasSeguridad extends StatelessWidget {
  const PantallaEvidenciasSeguridad({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Evidencias de Seguridad')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Introducción
              Card(
                color: TemaAplicacion.fondoClaro,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Este prototipo implementa prácticas de Desarrollo de Software Seguro y recomendaciones OWASP. '
                    'A continuación se describen los controles de seguridad implementados.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              SizedBox(height: 20),

              // 1. Validación de entrada
              TarjetaSeguridad(
                titulo: 'Validación de Entrada',
                contenido:
                    'Se valida tipo, longitud y formato de todos los datos antes de procesarlos. '
                    'No se confía en el cliente. Ejemplo: código de bien debe cumplir patrón [A-Z0-9-]{3,20}.',
                icono: Icons.check_circle_outline,
              ),
              SizedBox(height: 12),

              // 2. Sanitización
              TarjetaSeguridad(
                titulo: 'Sanitización de Entrada',
                contenido:
                    'Se eliminan espacios al inicio y final (trim) y se normalizan caracteres a mayúsculas. '
                    'Esta capa es separada de la validación para mantener responsabilidades claras.',
                icono: Icons.cleaning_services_outlined,
              ),
              SizedBox(height: 12),

              // 3. Lista blanca
              TarjetaSeguridad(
                titulo: 'Lista Blanca (Allowlist)',
                contenido:
                    'Solo se permiten caracteres específicos en códigos: A-Z, 0-9 y guion. '
                    'Se rechaza cualquier carácter no permitido, incluyendo comillas, punto y coma, etc.',
                icono: Icons.verified_outlined,
              ),
              SizedBox(height: 12),

              // 4. Fallo seguro
              TarjetaSeguridad(
                titulo: 'Fallo Seguro',
                contenido:
                    'Si un dato no cumple validación, la operación se rechaza sin procesarse. '
                    'Un bien no puede registrarse como revisado dos veces.',
                icono: Icons.security_outlined,
              ),
              SizedBox(height: 12),

              // 5. Manejo de errores
              TarjetaSeguridad(
                titulo: 'Manejo Seguro de Errores',
                contenido:
                    'La app muestra mensajes controlados y genéricos. No expone detalles técnicos como SQL, '
                    'nombres de tablas o rutas internas del servidor.',
                icono: Icons.info_outline,
              ),
              SizedBox(height: 12),

              // 6. Control de duplicados
              TarjetaSeguridad(
                titulo: 'Control de Duplicados',
                contenido:
                    'Un bien revisado mantiene su estado y no puede incrementar nuevamente el contador. '
                    'La lógica está centralizada en el servicio de inventario.',
                icono: Icons.block_outlined,
              ),
              SizedBox(height: 12),

              // 7. OWASP
              TarjetaSeguridad(
                titulo: 'OWASP Top 10 - Aplicado',
                contenido:
                    'A1: Injection (SQL/XSS) - Prevenido con lista blanca.\n'
                    'A2: Broken Auth - Validación local de credenciales.\n'
                    'A3: Sensitive Data - No se expone información interna.\n'
                    'A5: Broken Access - Controles simples pero efectivos.',
                icono: Icons.shield_outlined,
              ),
              SizedBox(height: 20),

              // Resumen técnico
              Text(
                'Capas de Seguridad Implementadas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 12),
              Card(
                color: TemaAplicacion.fondoCodigo,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _construirPuntoTecnico(
                        context,
                        '1. Sanitizador de Entrada',
                        'sanitizador_entrada.dart',
                      ),
                      SizedBox(height: 8),
                      _construirPuntoTecnico(
                        context,
                        '2. Validadores con Lista Blanca',
                        'validadores_seguridad.dart',
                      ),
                      SizedBox(height: 8),
                      _construirPuntoTecnico(
                        context,
                        '3. Servicio de Inventario',
                        'Centraliza lógica de negocio',
                      ),
                      SizedBox(height: 8),
                      _construirPuntoTecnico(
                        context,
                        '4. Modelos de Datos',
                        'Usuario, Bien, ResultadoValidación',
                      ),
                      SizedBox(height: 8),
                      _construirPuntoTecnico(
                        context,
                        '5. Pantallas Seguras',
                        'Validación antes de navegar',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Notas académicas
              Card(
                color: Color(0xFFaa3bff).withOpacity(0.1),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notas para Exposición Académica:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• El prototipo demuestra que la validación es responsabilidad del cliente y del servidor.\n'
                        '• La lista blanca es más segura que la lista negra.\n'
                        '• La centralización de lógica de negocio en servicios facilita mantenimiento.\n'
                        '• Los errores deben ser genéricos para no revelar arquitectura.\n'
                        '• Las reglas de duplicados están en la capa de negocio, no en la UI.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirPuntoTecnico(
    BuildContext context,
    String titulo,
    String descripcion,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.arrow_right, size: 16, color: TemaAplicacion.accentoMorado),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                descripcion,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: TemaAplicacion.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
