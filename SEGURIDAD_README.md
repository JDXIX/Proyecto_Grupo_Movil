# Sistema de Gestión de Inventario - Módulo Móvil

## Descripción

Prototipo académico de aplicación móvil Flutter enfocado en **Desarrollo de Software Seguro**. Implementa validación de datos, sanitización de entrada, lista blanca, fallo seguro y controles contra ataques según recomendaciones OWASP.

La aplicación simula el módulo operativo de un sistema de gestión de inventario donde los usuarios pueden buscar bienes, registrar revisiones y evidenciar controles de seguridad.

---

## Requisitos Previos

- Flutter 3.11.5 o superior
- Dart 3.11.5 o superior
- Android SDK o Xcode (según plataforma de desarrollo)
- Editor: VS Code o Android Studio

## Instalación

```bash
# Clonar o abrir el proyecto
cd Proyecto

# Obtener dependencias
flutter pub get

# Ejecutar en emulador o dispositivo
flutter run
```

---

## Credenciales de Prueba

```
Usuario:     jordy
Contraseña:  Movil2026
```

---

## Flujo de la Aplicación

### 1. Pantalla de Login
- Validación local de usuario y contraseña
- Mensajes de error controlados (no revela si usuario no existe o contraseña incorrecta)
- Reglas:
  - Usuario: 4-20 caracteres, solo [a-zA-Z0-9._-]
  - Contraseña: mínimo 6 caracteres

### 2. Menú Principal
- Muestra información del usuario logueado
- Estadísticas: Total de bienes, Revisados, Pendientes
- Opciones de navegación a otras funcionalidades

### 3. Buscar Bien por Código
- Ingresa código del bien (ej: BIE-001)
- Validación con lista blanca: [A-Z0-9-]{3,20}
- Rechaza intentos de inyección y caracteres inválidos
- Navega al detalle del bien si es válido

### 4. Escaneo Simulado
- Botones que simulan escaneo de códigos válidos
- Botones que simulan intentos de ataque (SQL Injection, XSS)
- Botones que simulan códigos inválidos
- Visualiza resultado del procesamiento

### 5. Detalle del Bien
- Información completa del bien
- Estado de revisión (Pendiente/Revisado)
- Botón para registrar revisión
- Impide duplicados: bien revisado no suma nuevamente

### 6. Evidencias de Seguridad
- Descripción de controles implementados
- Explicación de OWASP aplicado
- Referencias técnicas para exposición académica

---

## Controles de Seguridad Implementados

### Validación
- Validación por **lista blanca** (allowlist) en códigos: [A-Z0-9-]{3,20}
- Longitud mínima/máxima validada
- Tipos de dato verificados

### Sanitización
- `trim()`: Elimina espacios al inicio/final
- `toUpperCase()`: Normaliza a mayúsculas
- **No modifica contenido** para "hacerlo válido"

### Fallo Seguro
- Un bien revisado no puede registrarse nuevamente
- Lógica centralizada en el servicio
- Operación rechazada silenciosamente si falla validación

### Manejo Seguro de Errores
- Mensajes controlados y genéricos
- No expone SQL, nombres de tablas, rutas internas
- No diferencia entre "usuario no existe" vs "contraseña incorrecta"

### Protección contra Ataques
- **SQL Injection:** Rechazado por lista blanca
  ```
  ' OR '1'='1  → Rechazado
  '; DROP TABLE;  → Rechazado
  ```
- **XSS:** Rechazado por lista blanca
  ```
  alert('xss')  → Rechazado
  <script>...  → Rechazado
  ```

---

## Bienes de Prueba

| Código | Nombre | Descripción |
|--------|--------|-------------|
| BIE-001 | Computadora Portátil | Laptop HP EliteBook 15 pulgadas |
| BIE-002 | Monitor | Monitor Dell UltraSharp 27 pulgadas |
| BIE-003 | Teclado Mecánico | Teclado mecánico RGB personalizado |
| LAP-100 | Laptop Lenovo | Lenovo ThinkPad X13 Gen 3 |
| MON-200 | Monitor LG | LG 24 pulgadas Full HD |
| IMP-300 | Impresora Multifuncional | Canon ImageRunner 2730i |
| TEC-400 | Proyector | Epson EB-2250U Profesional |
| MOU-500 | Mouse Inalámbrico | Logitech MX Master 3S |

---

## Casos de Prueba Sugeridos

### ✓ Flujo Exitoso
1. Ingresar con `jordy` / `Movil2026`
2. Buscar `BIE-001`
3. Registrar revisión
4. Verificar que contador aumenta
5. Intentar registrar el mismo bien otra vez
6. Observar que no suma nuevamente

### ✗ Validación
1. Buscar `' OR '1'='1` → Rechazado
2. Buscar `###@@@` → Rechazado
3. Buscar `alert('xss')` → Rechazado
4. Buscar `XXX-999` → No encontrado (válido pero no existe)

### 🔍 Exploración
1. Ver menú principal y estadísticas
2. Usar escaneo simulado con casos válidos e inválidos
3. Consultar pantalla de evidencias de seguridad
4. Revisar que el menú muestra información correcta

---

## Arquitectura

### Capas de Seguridad

```
Entrada del Usuario
        ↓
    Sanitizador
   (trim, uppercase)
        ↓
    Validador
  (lista blanca)
        ↓
   Servicio de Negocio
  (lógica, duplicados)
        ↓
     UI (Resultado)
```

### Servicios

- **ServicioAutenticacionSimulado:** Maneja autenticación local (singleton)
- **ServicioInventarioSimulado:** Gestiona bienes y revisiones (singleton)

### Modelos

- **Usuario:** usuario, nombre, rol
- **Bien:** código, codigoBarras, nombre, descripción, responsable, ubicación, estado, observación
- **ResultadoValidacion:** esValido, mensaje, tipo

---

## Archivos Clave de Seguridad

### `lib/utilidades/validadores_seguridad.dart`
Contiene todas las reglas de validación con lista blanca:
- `validarUsuario()`
- `validarContrasena()`
- `validarCodigoBien()` ← Usa lista blanca [A-Z0-9-]{3,20}
- `esEntradaSospechosa()`
- `obtenerMensajeSeguro()`

### `lib/utilidades/sanitizador_entrada.dart`
Limpieza de entrada sin transformar peligrosamente:
- `normalizarCodigo()` → trim + toUpperCase
- `limpiarTextoBasico()`

### `lib/servicios/servicio_inventario_simulado.dart`
Lógica centralizada:
- `registrarRevision()` → Impide duplicados
- `obtenerTotalRevisados()`
- `obtenerTotalPendientes()`

---

## Consideraciones Académicas

Este prototipo demuestra:

1. **Validación >= Sanitización**
   - La sanitización prepara la entrada
   - La validación decide si es segura

2. **Lista Blanca > Lista Negra**
   - Solo se permiten caracteres específicos
   - Es más seguro que rechazar caracteres malos

3. **Centralización de Lógica**
   - Las reglas de negocio están en servicios
   - No duplicadas en la UI

4. **Mensajes Controlados**
   - No revela arquitectura interna
   - No diferencia errores para no ayudar a atacantes

5. **Fallo Seguro por Defecto**
   - Si algo no cumple validación, se rechaza
   - No hay "modo permisivo"

---

## Próximas Mejoras (No en Prototipo)

- [ ] Integrar con API real
- [ ] Almacenar token de autenticación seguro
- [ ] Usar HTTPS para comunicación
- [ ] Implementar cifrado de datos sensibles
- [ ] Agregar cámara real para escaneo
- [ ] Base de datos local encriptada
- [ ] Logs de auditoría
- [ ] 2FA (Autenticación de Dos Factores)

---

## Licencia

Prototipo académico - Uso libre para fines educativos.

## Autor

Desarrollado como prototipo de Desarrollo de Software Seguro en Flutter.
