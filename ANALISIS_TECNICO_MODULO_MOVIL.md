# Análisis Técnico del Módulo Móvil - Sistema de Gestión de Inventario

**Autor:** Equipo de Desarrollo  
**Fecha:** Junio de 2026  
**Tipo:** Documento Académico  
**Asignatura:** Aplicaciones Distribuidas  
**Enfoque:** Seguridad en Desarrollo de Software y Arquitectura de Sistemas Distribuidos

---

## Tabla de Contenidos

1. [Descripción General](#descripción-general)
2. [Estructura de Carpetas](#estructura-de-carpetas)
3. [Explicación de Archivos Dart](#explicación-de-archivos-dart)
4. [Pantallas Implementadas](#pantallas-implementadas)
5. [Flujos Internos](#flujos-internos)
6. [Aplicación de Principios de Seguridad](#aplicación-de-principios-de-seguridad)
7. [Perspectiva de Aplicaciones Distribuidas](#perspectiva-de-aplicaciones-distribuidas)
8. [Limitaciones Actuales](#limitaciones-actuales)
9. [Mejoras Futuras](#mejoras-futuras)

---

## Descripción General

### 1.1 Naturaleza del Módulo Móvil

El presente módulo móvil es un **cliente ligero de revisión de inventario** desarrollado en Flutter para la plataforma Android (y potencialmente iOS). Funciona como parte de una arquitectura distribuida donde el dispositivo móvil actúa como punto de acceso descentralizado para capturar y validar información de bienes en inventario.

### 1.2 Funcionalidad Principal

El módulo móvil cumple las siguientes funciones:

- **Autenticación Local Simulada:** Valida las credenciales del revisor contra un conjunto predefinido
- **Búsqueda de Bienes:** Localiza artículos por código en un inventario sincronizado
- **Escaneo Simulado:** Simula la captura de códigos de barras mediante interfaz interactiva
- **Registro de Revisión:** Marca bienes como revisados con control anti-duplicación
- **Validación Segura:** Aplica capas múltiples de validación y sanitización de entradas
- **Visualización de Evidencias:** Documenta los controles de seguridad implementados

### 1.3 Clasificación Arquitectónica

Desde la perspectiva de **Aplicaciones Distribuidas**, este módulo es:

- **Tipo:** Cliente ligero con lógica de presentación y validación local
- **Patrón:** Cliente-Servidor (simulado con datos en memoria)
- **Conectividad:** Actualmente desconectada; en producción se conectaría a API REST
- **Persistencia:** Datos en memoria durante la sesión (prototipo académico)
- **Sincronización:** No implementada (mejora futura)

---

## Estructura de Carpetas

```
lib/
├── main.dart                          # Punto de entrada de la aplicación
├── tema/
│   └── tema_aplicacion.dart          # Definición centralizada de estilos y colores
├── modelos/
│   ├── usuario.dart                   # Modelo de usuario autenticado
│   ├── bien.dart                      # Modelo de bien/artículo
│   └── resultado_validacion.dart      # Modelo para retornar resultados de validación
├── servicios/
│   ├── servicio_autenticacion_simulado.dart    # Lógica de autenticación
│   └── servicio_inventario_simulado.dart       # Lógica de inventario
├── utilidades/
│   ├── validadores_seguridad.dart     # Validación con reglas de seguridad
│   └── sanitizador_entrada.dart       # Limpieza de datos de entrada
├── widgets/
│   ├── boton_principal.dart           # Componente de botón reutilizable
│   ├── campo_seguro.dart              # Campo de entrada con validación
│   └── tarjeta_seguridad.dart         # Componente para mostrar información
└── pantallas/
    ├── pantalla_login.dart            # Autenticación del usuario
    ├── pantalla_menu_principal.dart   # Hub central de navegación
    ├── pantalla_buscar_bien.dart      # Búsqueda por código
    ├── pantalla_detalle_bien.dart     # Visualización y revisión de bien
    ├── pantalla_escaner_simulado.dart # Simulación de escaneo de código de barras
    └── pantalla_evidencias_seguridad.dart # Documentación de controles
```

### Justificación de la Estructura

La organización por carpetas sigue el patrón de **separación de responsabilidades**:

- **modelos:** Definen estructuras de datos (entidades del dominio)
- **servicios:** Implementan lógica de negocio y acceso a datos
- **utilidades:** Funciones transversales sin estado
- **widgets:** Componentes visuales reutilizables
- **pantallas:** Vistas completas que componen experiencias de usuario
- **tema:** Configuración global de estilos

Esta estructura facilita el **mantenimiento**, **testing** y **escalabilidad** del código.

---

## Explicación de Archivos Dart

### 2.1 lib/main.dart

**Propósito:** Punto de entrada de la aplicación Flutter

**Contenido:**
```dart
void main() {
  runApp(const AplicacionInventario());
}

class AplicacionInventario extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Gestión de Inventario - Módulo Móvil',
      theme: TemaAplicacion.crearTema(),
      home: const PantallaLogin(),
      debugShowCheckedModeBanner: false,
    );
  }
}
```

**Funcionalidad:**

- Define la raíz de la aplicación
- Aplica el tema centralizado de la aplicación
- Establece la pantalla inicial como `PantallaLogin`
- Desactiva el banner de debug mode

**Importancia:** Es el único punto de acceso; permite cambiar la configuración global en un único lugar.

---

### 2.2 lib/tema/tema_aplicacion.dart

**Propósito:** Definición centralizada de estilos visuales

**Elementos Principales:**

**Paleta de Colores:**
- Verde Principal (`#006b3a`): Identificación corporativa
- Verde Oscuro (`#004d29`): Contraste
- Rojo (`#cc0000`): Errores y alertas
- Dorado (`#e5b300`): Información de estado
- Acento Morado (`#aa3bff`): Elementos secundarios

**Componentes Configurados:**
- `AppBar`: Fondo verde, títulos centrados
- `ElevatedButton`: Estilo primario con verde
- `OutlinedButton`: Estilo secundario
- `TextFormField`: Bordes redondeados, validación visual
- `CardTheme`: Bordes suaves con sombras

**Tipografía:**
- Títulos: Pesos 600-700, tamaños 18-32px
- Cuerpo: Peso 400-500, tamaños 12-16px

**Ventajas:**
- Consistencia visual en toda la aplicación
- Cambios globales sin modificar cada pantalla
- Facilita el rebranding

---

### 2.3 lib/modelos/usuario.dart

**Propósito:** Estructura de datos para usuarios autenticados

```dart
class Usuario {
  final String usuario;      // Identificador único
  final String nombre;       // Nombre completo
  final String rol;          // Función dentro de la organización
}
```

**Campos:**
- `usuario`: Identificador técnico (ej: "jordy")
- `nombre`: Nombre legible (ej: "Jordy Quimbita")
- `rol`: Rol de acceso (ej: "Revisor")

**Responsabilidades:**
- Representar la identidad del usuario autenticado
- Transportar información del usuario entre capas

**Notas de Seguridad:**
- No almacena contraseña (principio de no retención de secretos)
- Se instancia solo tras autenticación exitosa

---

### 2.4 lib/modelos/bien.dart

**Propósito:** Estructura de datos para artículos del inventario

```dart
enum EstadoRevision { pendiente, revisado }

class Bien {
  final String codigo;               // Identificador único
  final String codigoBarras;         // Código de barras estándar
  final String nombre;               // Nombre del artículo
  final String descripcion;          // Detalles técnicos
  final String responsable;          // Persona asignada
  final String ubicacion;            // Localización física
  EstadoRevision estadoRevision;     // Estado mutable
  final String observacionSeguridad; // Notas de inspección
}
```

**Atributos:**

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `codigo` | `String` | Identificador primario (ej: BIE-001) |
| `codigoBarras` | `String` | EAN-13 estándar (ej: 6921765432100) |
| `nombre` | `String` | Descripción breve |
| `descripcion` | `String` | Especificaciones técnicas |
| `responsable` | `String` | Usuario responsable del bien |
| `ubicacion` | `String` | Dónde se encuentra físicamente |
| `estadoRevision` | `EstadoRevision` | Pendiente o Revisado (mutable) |
| `observacionSeguridad` | `String` | Hallazgos de inspección |

**Método:**
- `obtenerEstadoFormato()`: Convierte el enum a texto legible para UI

**Mutabilidad Controlada:**
- Solo `estadoRevision` es mutable para evitar inconsistencias
- Los demás campos son finales (no pueden cambiar post-instancia)

---

### 2.5 lib/modelos/resultado_validacion.dart

**Propósito:** Encapsular resultados de operaciones de validación

```dart
class ResultadoValidacion {
  final bool esValido;           // Resultado binario
  final String mensaje;          // Descripción para el usuario
  final String? tipo;            // Categoría opcional para clasificación
}
```

**Utilidad:**
- Retorna tanto el resultado como la razón
- Permite diferentes tipos de errores (`listaBlanca`, `usuarioInvalido`, etc.)
- Facilita mensajes específicos en la UI

**Ejemplo de Uso:**
```dart
ResultadoValidacion resultado = ValidadoresSeguridad.validarCodigoBien("BIE-001");
if (!resultado.esValido) {
  print(resultado.mensaje); // "Entrada rechazada por no cumplir el formato permitido."
}
```

---

### 2.6 lib/servicios/servicio_autenticacion_simulado.dart

**Propósito:** Lógica de autenticación de usuarios

**Patrón:** Singleton (una única instancia durante la aplicación)

**Credenciales Predefinidas:**
```
Usuario: jordy
Contraseña: Movil2026
Nombre: Jordy Quimbita
Rol: Revisor
```

**Métodos Principales:**

| Método | Parámetros | Retorna | Descripción |
|--------|-----------|---------|-------------|
| `iniciarSesion()` | usuario, contraseña | `bool` | Autentica y crea sesión |
| `cerrarSesion()` | — | `void` | Destruye sesión activa |
| `obtenerUsuarioActual()` | — | `Usuario?` | Retorna usuario activo o null |
| `tieneSesion()` | — | `bool` | Verifica sesión activa |

**Flujo de Autenticación:**

```
1. Usuario ingresa credenciales
2. Comparación de strings (usuario == "jordy" && contraseña == "Movil2026")
3. Si éxito: instanciar Usuario y marcar _sesionActiva = true
4. Si fallo: retornar false
```

**Limitaciones Actuales:**
- Credenciales hardcodeadas (solo para prototipo)
- Sin encriptación
- Sin tokens JWT
- Sin conexión a servidor

**Seguridad Implementada:**
- Verificación combinada (usuario Y contraseña ambos correctos)
- Estado de sesión independiente de la contraseña (no se guarda)

---

### 2.7 lib/servicios/servicio_inventario_simulado.dart

**Propósito:** Gestión de datos y lógica de negocio del inventario

**Patrón:** Singleton con datos en memoria

**Datos Inicializados:**

Se cargan 8 bienes de ejemplo con estados variados:
- 7 bienes con estado `Pendiente`
- 1 bien (`IMP-300`) con estado `Revisado`

**Métodos Principales:**

| Método | Parámetros | Retorna | Descripción |
|--------|-----------|---------|-------------|
| `obtenerBienes()` | — | `List<Bien>` | Retorna copia de la lista |
| `buscarPorCodigo()` | `String codigo` | `Bien?` | Busca por identificador primario |
| `buscarPorCodigoBarras()` | `String codigoBarras` | `Bien?` | Busca por EAN-13 |
| `registrarRevision()` | `String codigo` | `String` | Marca como revisado (anti-duplicación) |
| `obtenerTotalBienes()` | — | `int` | Cantidad total |
| `obtenerTotalRevisados()` | — | `int` | Cantidad completada |
| `obtenerTotalPendientes()` | — | `int` | Cantidad pendiente |
| `reiniciarBienes()` | — | `void` | Reset de estados (testing) |

**Lógica de Fallo Seguro en `registrarRevision()`:**

```dart
String registrarRevision(String codigo) {
  Bien? bien = buscarPorCodigo(codigo);
  
  if (bien == null) {
    return 'El bien no fue encontrado.';
  }
  
  // FALLO SEGURO: Evita duplicación
  if (bien.estadoRevision == EstadoRevision.revisado) {
    return 'Este bien ya fue revisado anteriormente. 
             El contador no fue modificado.';
  }
  
  bien.estadoRevision = EstadoRevision.revisado;
  return 'Revisión registrada exitosamente.';
}
```

**Características de Seguridad:**

1. **Control de Duplicados:** Un bien revisado no puede ser revisado nuevamente
2. **Centralización:** La lógica de negocio está en el servicio, no dispersa en pantallas
3. **Mensajes Controlados:** Retorna strings genéricos sin exponer detalles técnicos

---

### 2.8 lib/utilidades/validadores_seguridad.dart

**Propósito:** Validar datos de entrada aplicando reglas de seguridad

**Reglas Implementadas:**

#### 2.8.1 Validación de Usuario

```
Requerimientos:
- No vacío
- 4-20 caracteres
- Patrón: [a-zA-Z0-9._-]+
- Lista blanca: solo letras, números, punto, guion, guion bajo
```

**Casos Válidos:** `jordy`, `juan.perez`, `user-123`  
**Casos Rechazados:** `a` (muy corto), `user'; DROP`, `@#$` (caracteres inválidos)

#### 2.8.2 Validación de Contraseña

```
Requerimientos:
- No vacía
- Mínimo 6 caracteres
```

**Nota:** En prototipo no se valida complejidad; en producción incluiría mayúsculas, números, símbolos.

#### 2.8.3 Validación de Código de Bien (Lista Blanca)

```
Patrón: [A-Z0-9-]{3,20}
```

**Casos Válidos:** `BIE-001`, `LAP-100`, `MON-200`  
**Casos Rechazados:** 
- `bie-001` (minúsculas)
- `' OR '1'='1` (SQL Injection)
- `alert('xss')` (XSS)
- `###@@@` (caracteres especiales)

#### 2.8.4 Detección de Patrones de Ataque

```dart
static const List<String> _patronesAtaque = [
  "'", '"', "--", ";", "=", "/", "{", "}", 
  "(", ")", "<", ">", "alert", "script", "onerror", 
  "onclick", "drop", "insert", "update", "delete", 
  "select", "union", "or", "and",
];

static bool esEntradaSospechosa(String valor) {
  // Retorna true si contiene alguno de los patrones
}
```

**Ejemplos de Detección:**
- `' OR '1'='1` → Detecta `'` y `or`
- `<script>alert('xss')</script>` → Detecta `<`, `>`, `script`, `alert`
- `; DROP TABLE bienes;` → Detecta `;`, `DROP`

#### 2.8.5 Mensajes Seguros

```dart
static String obtenerMensajeSeguro(String tipoError) {
  switch (tipoError) {
    case 'usuarioInvalido':
      return 'El usuario ingresado no es válido.';
    case 'contrasenaIncorrecta':
      return 'Credenciales inválidas. Verifique la información ingresada.';
    case 'bienNoEncontrado':
      return 'El código del bien no fue encontrado en el inventario.';
    // ... más casos
    default:
      return 'Se presentó un problema. Intente nuevamente.';
  }
}
```

**Principio:** No revela si el usuario existe o si la contraseña es incorrecta; solo dice "Credenciales inválidas".

---

### 2.9 lib/utilidades/sanitizador_entrada.dart

**Propósito:** Limpiar datos de entrada antes de validar

**Métodos:**

| Método | Entrada | Salida | Descripción |
|--------|---------|--------|-------------|
| `limpiarTextoBasico()` | string | string trimmed | Elimina espacios inicial/final |
| `normalizarCodigo()` | "bie-001" | "BIE-001" | Trim + mayúsculas |
| `limpiarUsuario()` | "  jordy  " | "jordy" | Trim |
| `limpiarContrasena()` | "  pass  " | "pass" | Trim |

**Filosofía:**

```
SANITIZACIÓN ≠ VALIDACIÓN

Sanitización: Limpia el dato (trim, mayúsculas, etc.)
Validación: Verifica que cumpla requisitos de seguridad
```

**Flujo Correcto:**
```
1. Entrada bruta del usuario
2. Sanitizador: limpiar (trim, normalizar)
3. Validador: verificar contra lista blanca
4. Procesar con seguridad
```

**No Realiza:**
- Eliminación de caracteres peligrosos
- Escapado de caracteres especiales
- Conversión de formato compleja

Esas responsabilidades son del **validador**.

---

### 2.10 lib/widgets/boton_principal.dart

**Propósito:** Componente reutilizable de botón

**Propiedades:**

```dart
class BotonPrincipal extends StatelessWidget {
  final String etiqueta;              // Texto mostrado
  final VoidCallback alPresionar;     // Callback de click
  final bool esBotonSecundario;       // Tipo de botón
  final bool estaDeshabilitado;       // Estado
  final double? ancho;                // Ancho personalizado
}
```

**Variantes:**

1. **Botón Primario (por defecto)**
   - Fondo verde
   - Usado para acciones principales
   - Ejemplo: "Ingresar", "Buscar"

2. **Botón Secundario (`esBotonSecundario: true`)**
   - Bordes verdes, sin fondo
   - Usado para acciones alternas
   - Ejemplo: "Limpiar", "Cerrar Sesión"

**Estado Deshabilitado:**
- `onPressed: estaDeshabilitado ? null : alPresionar`
- Cuando null, el botón se ve deshabilitado automáticamente

**Reutilización:**
```dart
BotonPrincipal(
  etiqueta: 'Buscar',
  alPresionar: _buscarBien,
  esBotonSecundario: false,
  estaDeshabilitado: _cargando,
)
```

---

### 2.11 lib/widgets/campo_seguro.dart

**Propósito:** Campo de entrada con validación integrada

**Propiedades:**

```dart
class CampoSeguro extends StatefulWidget {
  final String etiqueta;              // Label visible
  final String? textoAyuda;           // Helper text
  final bool esContrasena;            // Ocultar/mostrar
  final TextEditingController? controlador;
  final Function(String)? alCambiar;  // Callback de cambio
  final String? Function(String?)? validador; // Validación Form
  final TextInputType tipoEntrada;    // Teclado específico
}
```

**Características:**

1. **Mascara de Contraseña:**
   - `obscureText: widget.esContrasena && !_mostrarContrasena`
   - Botón icon para toggle visibilidad

2. **Integración con Form:**
   - Usa `TextFormField` para validación automática

3. **Teclados Contextuales:**
   - `TextInputType.text` para usuario
   - `TextInputType.text` para código (personalizado)

**Ejemplo de Uso:**
```dart
CampoSeguro(
  etiqueta: 'Código del Bien',
  textoAyuda: 'Ej: BIE-001',
  validador: (valor) {
    // Retornar mensaje de error o null si válido
  },
)
```

---

### 2.12 lib/widgets/tarjeta_seguridad.dart

**Propósito:** Componente para mostrar información de seguridad

**Propiedades:**

```dart
class TarjetaSeguridad extends StatelessWidget {
  final String titulo;           // Encabezado
  final String contenido;        // Descripción
  final IconData icono;          // Icono visual
  final Color? colorFondo;       // Color personalizado
}
```

**Estructura:**
```
┌─────────────────────────┐
│ 🔒 Validación de Datos  │
│ Se valida tipo, longitud│
│ y formato de todos los  │
│ datos antes de procesar │
└─────────────────────────┘
```

**Utilización:**
- Pantalla de evidencias de seguridad
- Documentación de controles implementados
- Información educativa en la UI

---

## Pantallas Implementadas

### 3.1 Pantalla Login (pantalla_login.dart)

#### 3.1.1 Qué Muestra al Usuario

La pantalla de autenticación presenta:
- Icono de aplicación (inventario)
- Título: "Sistema de Gestión de Inventario"
- Subtítulo: "Módulo Móvil de Revisión"
- Dos campos de entrada: Usuario y Contraseña
- Botón de ingreso
- Tarjeta informativa con credenciales de prueba
- Mensajes de error si falla la autenticación

#### 3.1.2 Funcionalidad

**Flujo de Autenticación:**

```
┌─────────────────────────┐
│  Usuario ingresa datos  │
├─────────────────────────┤
│  Validación local       │
│  ├─ Usuario: 4-20 chars │
│  └─ Contraseña: 6+ chars│
├─────────────────────────┤
│  Sanitización           │
│  ├─ trim()              │
│  └─ Normalización       │
├─────────────────────────┤
│  Comparación de strings │
│  usuario == "jordy" &&  │
│  contraseña == "Movil26"│
├─────────────────────────┤
│  Resultado              │
│  ├─ Exitoso: Menu       │
│  └─ Fallo: Mensaje seguro
└─────────────────────────┘
```

**Validaciones en Tiempo Real:**
- Campo usuario: 4-20 caracteres, solo [a-zA-Z0-9._-]
- Campo contraseña: mínimo 6 caracteres
- Mensaje de error combinado (no revela si usuario o contraseña es incorrecto)

#### 3.1.3 Archivos Involucrados

| Archivo | Rol |
|---------|-----|
| `pantalla_login.dart` | Logica de pantalla y navegación |
| `validadores_seguridad.dart` | Validación de formato |
| `sanitizador_entrada.dart` | Limpieza de datos |
| `servicio_autenticacion_simulado.dart` | Verificación de credenciales |
| `campo_seguro.dart` | Campos de entrada |
| `boton_principal.dart` | Botón de acción |
| `tema_aplicacion.dart` | Estilos visuales |

#### 3.1.4 Qué Ocurre Internamente

**Pseudocódigo:**

```dart
// 1. Validación del formulario (Form validation)
if (!_formKey.currentState!.validate()) {
  return; // Evita continuar si hay errores de validación
}

// 2. Sanitización
String usuario = SanitizadorEntrada.limpiarUsuario(_controladorUsuario.text);
String contrasena = SanitizadorEntrada.limpiarContrasena(_controladorContrasena.text);

// 3. Simular delay (como si conectara a servidor)
await Future.delayed(Duration(milliseconds: 500));

// 4. Autenticación
bool autenticado = _servicioAuth.iniciarSesion(usuario, contrasena);

// 5. Resultado
if (autenticado) {
  // Navegar a menú principal (pushAndRemoveUntil limpia el stack)
  Navigator.of(context).pushAndRemoveUntil(...);
} else {
  // Mostrar mensaje seguro genérico
  _errorGeneral = ValidadoresSeguridad.obtenerMensajeSeguro('contrasenaIncorrecta');
}
```

**Seguridad Implementada:**

1. **Validación Doble:** Form + campo individual
2. **Sanitización Previa:** Antes de comparar credenciales
3. **Mensaje Genérico:** "Credenciales inválidas" (no especifica si usuario o contraseña)
4. **Sesión Aislada:** Al cerrar la app, se pierde la autenticación
5. **No Almacena Contraseña:** Solo verifica y descarta

**Credenciales de Prueba:**
```
Usuario: jordy
Contraseña: Movil2026
```

---

### 3.2 Pantalla Menú Principal (pantalla_menu_principal.dart)

#### 3.2.1 Qué Muestra al Usuario

Hub central con:
- Información del usuario (Bienvenido, Nombre, Rol)
- Estadísticas en grid (Total, Revisados, Pendientes)
- Información del prototipo
- 4 botones de navegación:
  - Buscar Bien por Código
  - Escaneo Simulado
  - Evidencias de Seguridad
  - Cerrar Sesión

#### 3.2.2 Funcionalidad

**Acceso Controlado:**
```dart
var usuarioActual = _servicioAuth.obtenerUsuarioActual();
if (usuarioActual == null) {
  return PantallaLogin(); // Fallo seguro: vuelve a login si no hay sesión
}
```

**Estadísticas Dinámicas:**
```dart
int totalBienes = _servicioInventario.obtenerTotalBienes();
int totalRevisados = _servicioInventario.obtenerTotalRevisados();
int totalPendientes = _servicioInventario.obtenerTotalPendientes();
```

Se actualizan cada vez que la pantalla vuelve a renderizarse.

#### 3.2.3 Archivos Involucrados

| Archivo | Rol |
|---------|-----|
| `pantalla_menu_principal.dart` | Lógica de menú |
| `servicio_autenticacion_simulado.dart` | Obtener usuario actual |
| `servicio_inventario_simulado.dart` | Estadísticas |
| `pantalla_login.dart` | Destino de cierre de sesión |
| `pantalla_buscar_bien.dart` | Destino de navegación |
| `pantalla_escaner_simulado.dart` | Destino de navegación |
| `pantalla_evidencias_seguridad.dart` | Destino de navegación |
| `boton_principal.dart` | Componentes de botones |
| `tema_aplicacion.dart` | Estilos |

#### 3.2.4 Qué Ocurre Internamente

**Protección Contra Retroceso:**
```dart
WillPopScope(
  onWillPop: () async => false, // Impide volver al login con botón atrás
  child: Scaffold(...),
)
```

**Navegación Segura:**
- Cada botón usa `Navigator.push()` para navegar sin remover el menú
- El menú actúa como punto de retorno

**Actualización de Estadísticas:**
- Cada vez que se vuelve de otra pantalla (implícitamente vía `setState`)

---

### 3.3 Pantalla Buscar Bien (pantalla_buscar_bien.dart)

#### 3.3.1 Qué Muestra al Usuario

- Instrucciones de uso
- Campo de entrada para código del bien
- Botones de acción: Buscar y Limpiar
- Resultado del búsqueda (éxito o error)
- Ejemplos de códigos válidos e inválidos

#### 3.3.2 Funcionalidad

**Flujo de Búsqueda:**

```
Usuario ingresa código
    ↓
┌─ SANITIZACIÓN ──────────────────┐
│ normalizarCodigo()              │
│ • Trim espacios                 │
│ • Convertir a mayúsculas        │
└─────────────────────────────────┘
    ↓
┌─ VALIDACIÓN (LISTA BLANCA) ────┐
│ validarCodigoBien()             │
│ • Verificar patrón [A-Z0-9-]    │
│ • Longitud 3-20 caracteres      │
│ • Rechazar patrones de ataque   │
└─────────────────────────────────┘
    ↓
┌─ BÚSQUEDA EN INVENTARIO ───────┐
│ buscarPorCodigo()               │
│ • Comparar en lista de bienes   │
│ • Retornar Bien o null          │
└─────────────────────────────────┘
    ↓
Navegar a pantalla de detalle
```

#### 3.3.3 Archivos Involucrados

| Archivo | Rol |
|---------|-----|
| `pantalla_buscar_bien.dart` | Lógica principal |
| `validadores_seguridad.dart` | Validación lista blanca |
| `sanitizador_entrada.dart` | Limpieza de datos |
| `servicio_inventario_simulado.dart` | Búsqueda |
| `pantalla_detalle_bien.dart` | Destino de navegación |
| `campo_seguro.dart` | Campo de entrada |
| `boton_principal.dart` | Botones de acción |

#### 3.3.4 Qué Ocurre Internamente

**Código Clave:**

```dart
void _buscarBien() {
  String codigoIngresado = _controladorCodigo.text;
  
  // Paso 1: Sanitizar
  String codigoSanitizado = SanitizadorEntrada.normalizarCodigo(codigoIngresado);
  
  // Paso 2: Validar
  ResultadoValidacion resultado = ValidadoresSeguridad.validarCodigoBien(codigoSanitizado);
  if (!resultado.esValido) {
    setState(() {
      _mensajeResultado = resultado.mensaje;
      _resultadoPositivo = false;
    });
    return;
  }
  
  // Paso 3: Buscar
  var bien = _servicioInventario.buscarPorCodigo(codigoSanitizado);
  if (bien == null) {
    setState(() {
      _mensajeResultado = ValidadoresSeguridad.obtenerMensajeSeguro('bienNoEncontrado');
      _resultadoPositivo = false;
    });
    return;
  }
  
  // Paso 4: Navegar
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => PantallaDetalleBien(bien: bien),
  )).then((_) {
    // Limpiar cuando vuelva
    _controladorCodigo.clear();
    _mensajeResultado = null;
  });
}
```

**Capas de Seguridad:**

1. **Sanitización:** Normaliza entrada antes de procesar
2. **Validación:** Verifica formato con lista blanca
3. **Mensaje Seguro:** No revela detalles internos
4. **Limpieza Post-Operación:** Borra datos sensibles

---

### 3.4 Pantalla Detalle Bien (pantalla_detalle_bien.dart)

#### 3.4.1 Qué Muestra al Usuario

- Estado actual de revisión (Pendiente o Revisado)
- Información completa del bien:
  - Código
  - Código de barras
  - Nombre
  - Descripción
  - Responsable
  - Ubicación
  - Observación de seguridad
- Botón de acción: "Registrar Revisión" (si está pendiente) o mensaje de confirmación (si está revisado)
- Resultado del registro
- Información educativa sobre seguridad

#### 3.4.2 Funcionalidad

**Control de Duplicados:**

```dart
if (_bienActualizado.estadoRevision == EstadoRevision.revisado) {
  // Mostrar: "Este bien ya ha sido revisado"
  // Deshabilitar botón
} else {
  // Mostrar botón "Registrar Revisión"
}
```

**Registro de Revisión:**

```dart
void _registrarRevision() async {
  setState(() { _cargando = true; });
  
  // Simular delay de API
  await Future.delayed(Duration(milliseconds: 500));
  
  // Llamar a servicio
  String resultado = _servicioInventario.registrarRevision(_bienActualizado.codigo);
  
  // Mostrar resultado
  setState(() {
    _cargando = false;
    _mensajeRevision = resultado;
    _esRevisionPositiva = _bienActualizado.estadoRevision == EstadoRevision.revisado;
  });
}
```

#### 3.4.3 Archivos Involucrados

| Archivo | Rol |
|---------|-----|
| `pantalla_detalle_bien.dart` | Lógica principal |
| `servicio_inventario_simulado.dart` | Registrar revisión |
| `boton_principal.dart` | Botón de acción |
| `tema_aplicacion.dart` | Estilos |
| `bien.dart` | Modelo de datos |

#### 3.4.4 Qué Ocurre Internamente

**Flujo de Registro:**

```
Usuario presiona "Registrar Revisión"
    ↓
┌─ VERIFICACIÓN ─────────────────┐
│ servicio.registrarRevision()    │
│ • ¿Bien existe?                 │
│ • ¿Ya fue revisado?             │
│ • FALLO SEGURO: Evita duplicado │
└─────────────────────────────────┘
    ↓
Bien NO revisado:
├─ Cambiar estado a REVISADO
├─ Retornar "Revisión registrada exitosamente"
└─ Mostrar mensaje positivo
    
    ↓
    
Bien YA revisado:
├─ NO cambiar estado
├─ Retornar "Este bien ya fue revisado anteriormente"
└─ Mostrar mensaje de alerta
```

**Seguridad Implementada:**

1. **Fallo Seguro:** No permite duplicación
2. **Centralización:** Lógica en servicio, no en pantalla
3. **Feedback Visual:** Botón deshabilitado tras revisión exitosa
4. **Mensajes Controlados:** No expone detalles técnicos

---

### 3.5 Pantalla Escaneo Simulado (pantalla_escaner_simulado.dart)

#### 3.5.1 Qué Muestra al Usuario

- Instrucciones de uso
- 3 grupos de botones simulando escaneos:
  1. **Escaneos Válidos:** BIE-001, LAP-100, MON-200
  2. **Escaneos Inválidos:** Códigos no existentes, caracteres inválidos
  3. **Intentos de Ataque:** SQL Injection, DROP TABLE, XSS
- Resultado del último escaneo (éxito, error, alerta, rechazado)
- Información educativa sobre protecciones

#### 3.5.2 Funcionalidad

**Simulación de Escaneo:**

Cada botón llama a `_procesarEscaneo()` con un código pre-definido, como si un lector QR hubiera escaneado.

**Casos de Prueba:**

**Válidos:**
- `BIE-001` → Bien encontrado, pendiente → Navega a detalle
- `LAP-100` → Bien encontrado, pendiente → Navega a detalle
- `MON-200` → Bien encontrado, pendiente → Navega a detalle

**Inválidos:**
- `XXX-999` → Validación pasa pero bien no existe → "Código no encontrado"
- `###@@@` → Falla validación lista blanca → "Entrada rechazada por no cumplir formato"

**Ataques:**
- `' OR '1'='1` → Detecta comilla y "or" → "Entrada rechazada"
- `'; DROP TABLE bienes;--` → Detecta punto y coma, DROP → "Entrada rechazada"
- `alert('xss')` → Detecta comilla, alert → "Entrada rechazada"

#### 3.5.3 Archivos Involucrados

| Archivo | Rol |
|---------|-----|
| `pantalla_escaner_simulado.dart` | Lógica de escaneo |
| `validadores_seguridad.dart` | Validación y detección |
| `sanitizador_entrada.dart` | Limpieza |
| `servicio_inventario_simulado.dart` | Búsqueda |
| `pantalla_detalle_bien.dart` | Destino navegación |
| `tema_aplicacion.dart` | Estilos |

#### 3.5.4 Qué Ocurre Internamente

**Pseudo-código del Procesamiento:**

```dart
void _procesarEscaneo(String codigoEscaneado) {
  // Paso 1: Sanitizar
  String codigoSanitizado = SanitizadorEntrada.normalizarCodigo(codigoEscaneado);
  
  // Paso 2: Validar lista blanca
  ResultadoValidacion validacion = ValidadoresSeguridad.validarCodigoBien(codigoSanitizado);
  if (!validacion.esValido) {
    setState(() {
      _ultimoResultado = validacion.mensaje;
      _tipoResultado = 'rechazado';
    });
    return; // ← FALLO SEGURO: rechaza entrada sospechosa
  }
  
  // Paso 3: Buscar en inventario
  var bien = _servicioInventario.buscarPorCodigo(codigoSanitizado);
  if (bien == null) {
    setState(() {
      _ultimoResultado = 'Código no encontrado en el inventario.';
      _tipoResultado = 'error';
    });
    return;
  }
  
  // Paso 4: Verificar duplicados
  if (bien.estadoRevision.toString().contains('revisado')) {
    setState(() {
      _ultimoResultado = 'Este bien ya fue revisado anteriormente.';
      _tipoResultado = 'alerta'; // Alerta pero no error
    });
    return; // ← No navega si ya fue revisado
  }
  
  // Paso 5: Éxito - Navegar
  setState(() {
    _ultimoResultado = 'Bien encontrado: ${bien.nombre}';
    _tipoResultado = 'exito';
  });
  
  Future.delayed(Duration(milliseconds: 300)).then((_) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PantallaDetalleBien(bien: bien),
    ));
  });
}
```

**Diferenciación de Resultados:**

| Tipo | Color | Icono | Acción |
|------|-------|-------|--------|
| `exito` | Verde | ✓ check | Navega a detalle |
| `error` | Rojo | ! error | Muestra mensaje |
| `alerta` | Dorado | ⚠ warning | Muestra mensaje |
| `rechazado` | Rojo | 🔒 security | Bloquea entrada |

---

### 3.6 Pantalla Evidencias de Seguridad (pantalla_evidencias_seguridad.dart)

#### 3.6.1 Qué Muestra al Usuario

Documentación de controles de seguridad implementados mediante tarjetas educativas:

1. **Validación de Entrada**
2. **Sanitización de Entrada**
3. **Lista Blanca (Allowlist)**
4. **Fallo Seguro**
5. **Manejo Seguro de Errores**
6. **Control de Duplicados**
7. **OWASP Top 10 - Aplicado**

Además:
- Listado de capas técnicas implementadas
- Notas académicas para exposición

#### 3.6.2 Funcionalidad

**Pantalla Informativa:**
- No tiene campos de entrada
- Solo presenta información
- Usa componente `TarjetaSeguridad` para cada evidencia

**Propósito Académico:**
- Documentar controles implementados
- Facilitar exposición del proyecto
- Demostrar cumplimiento de requisitos de seguridad

#### 3.6.3 Archivos Involucrados

| Archivo | Rol |
|---------|-----|
| `pantalla_evidencias_seguridad.dart` | Contenido informativo |
| `tarjeta_seguridad.dart` | Componente de presentación |
| `tema_aplicacion.dart` | Estilos |

---

## Flujos Internos

### 4.1 Flujo de Login

```
┌──────────────────────────┐
│  PANTALLA LOGIN          │
│  Usuario: [         ]    │
│  Contraseña: [     ]     │
│  [    Ingresar    ]      │
└──────────────────────────┘
         ↓ (Usuario presiona Ingresar)
┌──────────────────────────┐
│  VALIDACIÓN FORM         │
│  ✓ Usuario válido?       │
│  ✓ Contraseña válida?    │
└──────────────────────────┘
         ↓ (Si falla)
    Mostrar errores en campos
         ↓ (Si pasa)
┌──────────────────────────┐
│  SANITIZACIÓN            │
│  user.trim()             │
│  pass.trim()             │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  SIMULACIÓN DE DELAY     │
│  await 500ms (API call)  │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  AUTENTICACIÓN           │
│  "jordy" == "jordy" ✓    │
│  "Movil2026" == pass ✓   │
└──────────────────────────┘
         ↓ (Exitoso)
┌──────────────────────────┐
│  CREAR SESIÓN            │
│  Usuario actual = Jorge  │
│  Sesión activa = true    │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  NAVEGAR                 │
│  pushAndRemoveUntil(Menu)│
│  (limpia stack)          │
└──────────────────────────┘

         ↗ (Fallido)
    _errorGeneral = "Credenciales inválidas"
    (No especifica usuario o contraseña)
```

### 4.2 Flujo de Búsqueda de Bien

```
┌──────────────────────────┐
│  PANTALLA BUSCAR BIEN    │
│  Código: [BIE-001   ]    │
│  [    Buscar    ]        │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  SANITIZACIÓN            │
│  • trim()                │
│  • toUpperCase()         │
│  Resultado: "BIE-001"    │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  VALIDACIÓN LISTA BLANCA │
│  Patrón: [A-Z0-9-]{3,20}│
│  • ¿Cumple formato?      │
│  • ¿No contiene sql?     │
│  • ¿No contiene xss?     │
└──────────────────────────┘
         ↓ (Falla validación)
    Error: "Entrada rechazada por no cumplir formato"
    return (No procesa)
         ↓ (Pasa validación)
┌──────────────────────────┐
│  BÚSQUEDA EN INVENTARIO  │
│  bienes.firstWhere(b =>  │
│    b.codigo == "BIE-001")│
└──────────────────────────┘
         ↓ (No encontrado)
    Error: "Código del bien no fue encontrado"
    return
         ↓ (Encontrado)
┌──────────────────────────┐
│  OBTENER BIEN            │
│  Bien {                  │
│    codigo: "BIE-001"     │
│    nombre: "Laptop"      │
│    estado: PENDIENTE     │
│  }                       │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  NAVEGAR A DETALLE       │
│  push(PantallaDetalle,   │
│    bien: bien)           │
└──────────────────────────┘
```

### 4.3 Flujo de Escaneo Simulado

```
┌──────────────────────────┐
│  USUARIO PRESIONA BOTÓN  │
│  "Escanear BIE-001"      │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  CAPTURA CÓDIGO          │
│  codigoEscaneado =       │
│    "BIE-001"             │
└──────────────────────────┘
         ↓ (Igual al flujo de búsqueda)

     SANITIZAR
         ↓
     VALIDAR (LISTA BLANCA)
         ↓
     BUSCAR EN INVENTARIO
         ↓
     VERIFICAR ESTADO
```

### 4.4 Flujo de Registro de Revisión

```
┌──────────────────────────┐
│  PANTALLA DETALLE BIEN   │
│  Estado: PENDIENTE       │
│  [Registrar Revisión]    │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  VERIFICAR ESTADO        │
│  ¿Bien ya revisado?      │
└──────────────────────────┘
         ↓ (Ya revisado)
    Mostrar: "Este bien ya fue revisado"
    Deshabilitar botón
         ↓ (No revisado)
┌──────────────────────────┐
│  REGISTRAR REVISIÓN      │
│  servicio.               │
│    registrarRevision()   │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  CAMBIAR ESTADO          │
│  bien.estadoRevision =   │
│    EstadoRevision.       │
│      revisado            │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  RETORNAR MENSAJE        │
│  "Revisión registrada    │
│   exitosamente."         │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  ACTUALIZAR UI           │
│  • Mostrar mensaje verde │
│  • Desabilitar botón     │
│  • Estado → REVISADO     │
└──────────────────────────┘
```

### 4.5 Flujo de Control de Duplicados

```
┌──────────────────────────┐
│  BIEN ENCONTRADO         │
│  Estado: REVISADO        │
│  (Ya fue revisado antes)  │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  USUARIO PRESIONA        │
│  "Registrar Revisión"    │
│  (nuevamente)            │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  VERIFICACIÓN EN         │
│  SERVICIO                │
│                          │
│  if (bien.estado ==      │
│      REVISADO)           │
└──────────────────────────┘
         ↓ (True)
┌──────────────────────────┐
│  FALLO SEGURO            │
│  NO modificar estado     │
│  NO cambiar contador     │
│  Retornar mensaje:       │
│  "Este bien ya fue       │
│   revisado anteriormente"│
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  RESULTADO               │
│  • Mensaje de alerta     │
│  • Botón sigue           │
│    deshabilitado         │
│  • Contador sin cambios  │
└──────────────────────────┘

VENTAJA: La lógica está centralizada en el servicio,
no en la pantalla. Garantiza consistencia.
```

### 4.6 Flujo de Rechazo de Entrada Inválida

```
┌──────────────────────────┐
│  USUARIO INGRESA         │
│  " ' OR '1'='1 "         │
│  (SQL Injection)         │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  SANITIZACIÓN            │
│  trim() → "' OR '1'='1"  │
│  toUpperCase() (igual)   │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  VALIDACIÓN LISTA BLANCA │
│  Patrón: [A-Z0-9-]{3,20}│
│                          │
│  ¿Coincide? NO           │
│  • Contiene comilla      │
│  • Contiene espacio      │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  DETECCIÓN DE PATRONES   │
│  _patronesAtaque         │
│  • "'," presente ✓       │
│  • "or," presente ✓      │
│  ACCIÓN: Bloquear        │
└──────────────────────────┘
         ↓
┌──────────────────────────┐
│  RECHAZO SILENCIOSO      │
│  NO procesar entrada     │
│  Mostrar mensaje seguro: │
│  "Entrada rechazada por  │
│   no cumplir formato"    │
│  (No expone detalles)    │
└──────────────────────────┘
```

---

## Aplicación de Principios de Seguridad

### 5.1 Validación de Datos de Entrada

**Definición:** Verificar que los datos cumplan requisitos de tipo, longitud y formato antes de procesarlos.

**Implementación en el Proyecto:**

#### 5.1.1 Usuario

**Regla:**
```
- No vacío
- 4-20 caracteres
- Patrón: [a-zA-Z0-9._-]+
```

**Código:**
```dart
static ResultadoValidacion validarUsuario(String usuario) {
  usuario = usuario.trim();
  if (usuario.isEmpty) {
    return ResultadoValidacion(esValido: false, 
      mensaje: 'El usuario es requerido.');
  }
  if (usuario.length < 4 || usuario.length > 20) {
    return ResultadoValidacion(esValido: false, 
      mensaje: 'El usuario debe tener entre 4 y 20 caracteres.');
  }
  RegExp patronUsuario = RegExp(r'^[a-zA-Z0-9._-]+$');
  if (!patronUsuario.hasMatch(usuario)) {
    return ResultadoValidacion(esValido: false, 
      mensaje: 'El usuario contiene caracteres no permitidos.');
  }
  return ResultadoValidacion(esValido: true, 
    mensaje: 'Usuario válido.');
}
```

**Casos de Prueba:**
- ✓ `jordy` (válido)
- ✗ `a` (muy corto)
- ✗ `' OR '1'='1` (caracteres no permitidos)

#### 5.1.2 Código de Bien

**Regla:**
```
Patrón: [A-Z0-9-]{3,20}
```

**Ejemplos Válidos:**
- `BIE-001` ✓
- `LAP-100` ✓
- `MON-200` ✓

**Ejemplos Rechazados:**
- `bie-001` ✗ (minúsculas)
- `' OR '1'='1` ✗ (SQL Injection)
- `###@@@` ✗ (caracteres especiales)

**Ventaja:** La lista blanca es más segura que lista negra porque solo permite lo conocido.

### 5.2 Sanitización

**Definición:** Limpieza de datos para normalizar su formato sin eliminar contenido legítimo.

**Implementación:**

```dart
class SanitizadorEntrada {
  static String limpiarTextoBasico(String valor) => valor.trim();
  
  static String normalizarCodigo(String valor) {
    String limpiado = valor.trim();
    return limpiado.toUpperCase();
  }
}
```

**Flujo Correcto:**

```
Entrada: "  bie-001  "
  ↓
Sanitización: trim() + toUpperCase() = "BIE-001"
  ↓
Validación: ¿Cumple [A-Z0-9-]{3,20}? Sí ✓
  ↓
Procesar con seguridad
```

**Lo que NO hace:**
- Escapar caracteres especiales
- Eliminar caracteres peligrosos
- Cambiar significado del dato

Esas responsabilidades corresponden al validador.

### 5.3 Lista Blanca (Allowlist)

**Definición:** Especificar explícitamente qué está PERMITIDO, en lugar de qué está prohibido.

**Ventajas sobre Lista Negra:**

| Aspecto | Lista Blanca | Lista Negra |
|--------|--------------|-------------|
| Seguridad | Mayor | Menor |
| Mantenimiento | Más explícito | Requiere actualizar constantemente |
| Nuevos Ataques | Se rechazan automáticamente | Necesita parcheo |
| Falsos Positivos | Mínimos | Posibles |

**Implementación en el Proyecto:**

```dart
// Lista blanca para código de bien
static const String _patronCodigoBien = r'^[A-Z0-9-]{3,20}$';

// Solo acepta:
// - Letras mayúsculas (A-Z)
// - Números (0-9)
// - Guion (-)
// - Longitud 3-20 caracteres

// Rechaza automáticamente:
// - Minúsculas
// - Caracteres especiales
// - Espacios
// - Comillas
// - Punto y coma
```

**Ejemplo de Ataque Bloqueado:**

```
Entrada: "BIE-001'; DROP TABLE bienes;--"
Sanitización: "BIE-001'; DROP TABLE BIENES;--"
Validación: ¿Cumple [A-Z0-9-]{3,20}? 
  - Contiene comilla? Sí → NO COINCIDE
  - Contiene punto y coma? Sí → NO COINCIDE
  - Contiene guion doble? Sí → NO COINCIDE
Resultado: RECHAZADO
```

### 5.4 Manejo Seguro de Errores

**Definición:** Proporcionar retroalimentación útil al usuario sin exponer información técnica del sistema.

**Principio:** **No revelar detalles internos.**

**Implementación:**

```dart
// ❌ INSEGURO
"Usuario 'juan' no existe en base de datos"
// Revela que existe base de datos y estructura

// ❌ INSEGURO
"SQL Error: Table 'bienes' not found"
// Expone nombres de tablas

// ✅ SEGURO
"Credenciales inválidas. Verifique la información ingresada."
// Genérico, no especifica si es usuario o contraseña
```

**Mensajes Seguros Implementados:**

```dart
static String obtenerMensajeSeguro(String tipoError) {
  switch (tipoError) {
    case 'usuarioInvalido':
      return 'El usuario ingresado no es válido.';
    case 'contrasenaIncorrecta':
      return 'Credenciales inválidas. Verifique la información ingresada.';
    case 'bienNoEncontrado':
      return 'El código del bien no fue encontrado en el inventario.';
    case 'listaBlanca':
      return 'Entrada rechazada por no cumplir el formato permitido.';
    default:
      return 'Se presentó un problema. Intente nuevamente.';
  }
}
```

**Ventajas:**

1. **No Ayuda a Atacantes:** No revelan estructura interna
2. **Legible para Usuario:** Claro qué hacer
3. **Cumple Normativas:** No expone datos sensibles

### 5.5 Prevención de SQL Injection

**Definición:** Evitar que datos del usuario se interpreten como comandos SQL.

**En Entorno Cliente (Dart/Flutter):**

Como el módulo móvil no se conecta directamente a BD (usa servicios simulados), la prevención es principalmente en validación.

**Mecanismo:**

```
Entrada: "' OR '1'='1"
  ↓
Validación Lista Blanca: ¿Patrón [A-Z0-9-]{3,20}?
  → Contiene comilla (') → NO
  → Contiene comilla de cierre (') → NO
  → No coincide
  ↓
RECHAZADO (nunca llega a servidor)
```

**En Producción (con API):**

1. **Parámetros Vinculados:** Usar prepared statements
   ```dart
   // ✓ SEGURO
   SELECT * FROM bienes WHERE codigo = ?
   
   // ✗ INSEGURO
   SELECT * FROM bienes WHERE codigo = '$codigo'
   ```

2. **Validación en Servidor:** Lista blanca del lado del servidor
3. **ORM:** Usar abstracción de datos

### 5.6 Prevención de XSS (Cross-Site Scripting)

**Definición:** Evitar que se inyecte código JavaScript que se ejecute en navegador o app.

**En Flutter (Cliente Móvil):**

Como Flutter no ejecuta JavaScript en UI, la prevención es por validación.

**Mecanismo:**

```
Entrada: "alert('xss')"
  ↓
Sanitización: "ALERT('XSS')" (mayúsculas)
  ↓
Validación: ¿Contiene patrones de ataque?
  - "alert" → SÍ
  - "script" → NO
  - "onclick" → NO
  ↓
RECHAZADO: "Entrada rechazada por no cumplir formato"
```

**Patrones Detectados:**

```dart
static const List<String> _patronesAtaque = [
  "alert", "script", "onerror", "onclick", ...
];
```

### 5.7 Fallo Seguro

**Definición:** Cuando algo falla, el sistema debería estar en estado seguro, no comprometido.

**Implementación en Control de Duplicados:**

```dart
String registrarRevision(String codigo) {
  Bien? bien = buscarPorCodigo(codigo);
  
  // Fallo seguro 1: No existe
  if (bien == null) {
    return 'El bien no fue encontrado.';
    // No procesa, retorna mensaje
  }
  
  // Fallo seguro 2: Ya fue revisado
  if (bien.estadoRevision == EstadoRevision.revisado) {
    return 'Este bien ya fue revisado anteriormente. 
             El contador no fue modificado.';
    // NO modifica estado
    // NO incrementa contador
    // Garantiza consistencia
  }
  
  // Solo si ambas verificaciones pasan
  bien.estadoRevision = EstadoRevision.revisado;
  return 'Revisión registrada exitosamente.';
}
```

**Garantías:**

1. Un bien revisado no puede volver a revisarse
2. El contador nunca se incrementa si estado es revisado
3. Mensajes hacen transparente el por qué no se procesó

### 5.8 OWASP Top 10 Aplicado

**OWASP 2021:** Top 10 vulnerabilidades en aplicaciones web/móvil

#### A1: Broken Access Control

**En el Proyecto:**

```dart
// ✓ Acceso controlado: solo usuarios autenticados
var usuarioActual = _servicioAuth.obtenerUsuarioActual();
if (usuarioActual == null) {
  return PantallaLogin(); // Fallo seguro
}
```

#### A2: Cryptographic Failures

**Nota:** Proyecto es prototipo; en producción usar:
- HTTPS para transmisión
- Almacenamiento seguro de credenciales
- Cifrado de datos sensibles

#### A3: Injection (SQL, XSS, etc.)

**Mitigado por:**
- Lista blanca de códigos
- Sanitización de entrada
- Validación antes de procesamiento
- Detección de patrones de ataque

#### A5: Broken Authentication

**En el Proyecto:**

```dart
// ✓ Validación local de credenciales
bool iniciarSesion(String usuario, String contrasena) {
  if (usuario == _usuarioValido && contrasena == _contrasenaValida) {
    _usuarioActual = Usuario(...);
    _sesionActiva = true;
    return true;
  }
  return false;
}
```

#### A6: Sensitive Data Exposure

**Protecciones:**

```dart
// ✓ No almacenar contraseña
// ✓ Usar enums para estados (no strings)
// ✓ Mensajes genéricos (no exponen estructura)
// ✓ Validación de usuario, no contraseña
```

#### A7: XML External Entity (XXE)

**N/A en cliente móvil** (no procesa XML externo)

#### A8: Software and Data Integrity Failures

**En el Proyecto:**

```dart
// ✓ Lógica centralizada en servicios (no duplicada)
// ✓ Enum para estados (no string mutable)
// ✓ Validación antes de cualquier operación
```

---

## Perspectiva de Aplicaciones Distribuidas

### 6.1 El Móvil como Cliente

En una arquitectura distribuida, el módulo móvil actúa como **cliente ligero** descentralizado:

```
┌─────────────┐
│   SERVIDOR  │ (Base de datos central)
│   Backend   │ (Lógica de negocio)
│   API REST  │
└──────┬──────┘
       │ HTTP/HTTPS
       │ JSON
┌──────┴──────┐
│    MÓVIL    │ (Cliente ligero)
│  Android    │ (Interfaz usuario)
│  iOS        │ (Validación local)
└─────────────┘
```

**Responsabilidades del Cliente Móvil:**

| Responsabilidad | Descripción |
|-----------------|-------------|
| **Presentación** | Renderizar interfaz usuario |
| **Validación Local** | Validar datos antes de enviar |
| **Sanitización** | Limpiar entrada |
| **Seguridad Local** | Controles de sesión |
| **Almacenamiento Local** | Caché temporal (si aplica) |

**Responsabilidades del Servidor:**

| Responsabilidad | Descripción |
|-----------------|-------------|
| **Lógica Negocio** | Reglas del dominio |
| **Persistencia** | Base de datos |
| **Autenticación Real** | JWT, OAuth, etc. |
| **Autorización** | Control de acceso |
| **Auditoría** | Logs de operaciones |
| **Validación Final** | Nunca confiar en cliente |

### 6.2 Servicios Simulados como Reemplazo Temporal

**Justificación:**

El proyecto utiliza servicios simulados (en memoria) como preparación para una API real.

```dart
// Prototipo: Datos en memoria
final List<Bien> _bienes = [
  Bien(codigo: 'BIE-001', ...),
  Bien(codigo: 'BIE-002', ...),
];

// Producción: API REST
final ApiClient _api = ApiClient('https://api.servidor.com');
```

**Ventajas del Enfoque:**

1. **Desarrollo Independiente:** Móvil sin esperar backend
2. **Testing Rápido:** No requiere red
3. **Prototipado:** Validar UX sin infraestructura
4. **Transición Suave:** Cambiar servicio sin modificar pantallas

### 6.3 Separación de Responsabilidades

**Patrón Implementado:**

```
┌─────────────────────────────────────┐
│   PANTALLA (Presentación)           │
│   • Renderizar UI                   │
│   • Capturar eventos usuario        │
│   • Mostrar resultados              │
└──────────────┬──────────────────────┘
               │
               ↓
┌─────────────────────────────────────┐
│   WIDGETS (Componentes Reutilizables)│
│   • CampoSeguro (entrada)           │
│   • BotonPrincipal (acción)         │
│   • TarjetaSeguridad (presentación) │
└──────────────┬──────────────────────┘
               │
               ↓
┌─────────────────────────────────────┐
│   SERVICIOS (Lógica de Negocio)     │
│   • ServicioAutenticacionSimulado   │
│   • ServicioInventarioSimulado      │
│   • Mantienen estado                │
│   • Centralización de reglas        │
└──────────────┬──────────────────────┘
               │
               ↓
┌─────────────────────────────────────┐
│   MODELOS (Estructuras de Datos)    │
│   • Usuario                         │
│   • Bien                            │
│   • ResultadoValidacion             │
└──────────────┬──────────────────────┘
               │
               ↓
┌─────────────────────────────────────┐
│   UTILIDADES (Funciones Transversales)
│   • ValidadoresSeguridad            │
│   • SanitizadorEntrada              │
│   • Sin estado                      │
└─────────────────────────────────────┘
```

**Beneficios:**

1. **Mantenimiento:** Cambiar servicio sin tocar pantallas
2. **Testing:** Testear servicios independientemente
3. **Escalabilidad:** Agregar nuevas funciones sin afectar existentes
4. **Reutilización:** Componentes usados en múltiples pantallas

### 6.4 Cómo en Producción se Integraría con API REST

**Transición de Servicio Simulado a API Real:**

**Actual (Prototipo):**

```dart
class ServicioInventarioSimulado {
  List<Bien> _bienes = [...]; // En memoria
  
  Bien? buscarPorCodigo(String codigo) {
    return _bienes.firstWhere((b) => b.codigo == codigo);
  }
}
```

**Futuro (Producción):**

```dart
class ServicioInventarioAPI {
  final String baseUrl = 'https://api.servidor.com';
  
  Future<Bien?> buscarPorCodigo(String codigo) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bienes/$codigo'),
      headers: {'Authorization': 'Bearer $token'},
    );
    
    if (response.statusCode == 200) {
      return Bien.fromJson(json.decode(response.body));
    }
    return null;
  }
}
```

**Cambio en Pantalla (Mínimo):**

```dart
// Prototipo
final _servicio = ServicioInventarioSimulado();

// Producción (solo cambiar instancia)
final _servicio = ServicioInventarioAPI();

// El resto del código permanece igual
var bien = _servicio.buscarPorCodigo(codigo);
```

### 6.5 Por Qué el Móvil No Debe Conectarse Directamente a la Base de Datos

**Razones de Seguridad:**

1. **Exposición de Credenciales:** Hardcodear credenciales BD en app
2. **Protocolo Inseguro:** Database protocols (SQL, etc.) no son seguros en internet
3. **Escalabilidad:** Conexiones directas sobrecargan BD
4. **Auditoría:** No hay punto de registro centralizado
5. **Control de Acceso:** Difícil aplicar permisos granulares

**Solución: API REST**

```
Cliente Móvil
    ↓ HTTP/HTTPS
API REST (Interfaz controlada)
    ↓ Protocolo BD
Base de Datos
```

**Ventajas:**

- API valida y autoriza TODAS las operaciones
- Credenciales BD protegidas en servidor
- Logging centralizado
- Scalabilidad mediante cache, load balancing
- Versionamiento de API

---

## Limitaciones Actuales

### 7.1 No hay API Real

**Actual:** Servicios simulados con datos en memoria

**Implicaciones:**

```
❌ No hay persistencia (datos se pierden al cerrar app)
❌ No hay sincronización con otros dispositivos
❌ No hay comunicación de red
❌ Datos nunca llegan a servidor central
```

**Para Producción:**

```
Implementar API REST con endpoints:
POST   /auth/login              → Autenticación
POST   /auth/logout             → Cierre sesión
GET    /bienes                  → Listar todos
GET    /bienes/:codigo          → Buscar por código
POST   /bienes/:codigo/revisar  → Registrar revisión
```

### 7.2 No hay Base de Datos Real

**Actual:** Datos en memoria se reinician cada vez que se ejecuta la app

**Implicaciones:**

```
❌ No hay histórico de revisiones
❌ No hay auditoría
❌ No hay sincronización de estados
❌ Cada instancia de app tiene datos distintos
```

**Para Producción:**

```
Implementar BD centralizada (PostgreSQL, MongoDB, etc.):
- Tabla: bienes (código, nombre, responsable, etc.)
- Tabla: revisiones (bien_id, usuario_id, fecha, etc.)
- Tabla: usuarios (usuario, nombre, rol, etc.)
- Índices para búsquedas rápidas
- Backups automáticos
```

### 7.3 No hay Cámara Real

**Actual:** Botones simulan escaneo de códigos de barras

**Implicaciones:**

```
❌ No se pueden escanear códigos físicos
❌ No hay captura de imágenes
❌ No hay detección de códigos QR
```

**Para Producción:**

```dart
// Usar plugin: camera y barcode_scan
import 'package:barcode_scan2/barcode_scan2.dart';

Future<void> escanearCodigoBarras() async {
  try {
    var resultado = await BarcodeScanner.scan();
    String codigoEscaneado = resultado.rawContent;
    _procesarEscaneo(codigoEscaneado);
  } catch (e) {
    // Manejar errores
  }
}
```

### 7.4 No hay Autenticación JWT Real

**Actual:** Credenciales hardcodeadas, validación local

**Implicaciones:**

```
❌ No hay tokens seguros
❌ No hay expiración de sesión
❌ No hay renovación de tokens
❌ No hay revocación remota
```

**Para Producción:**

```dart
// Flujo JWT:
1. POST /auth/login (usuario, contraseña)
2. Servidor retorna: { access_token, refresh_token }
3. Guardar tokens en KeyChain/Vault seguro
4. Incluir token en headers: Authorization: Bearer token
5. Si expira: usar refresh_token para nuevo access_token
6. POST /auth/logout para revocación
```

### 7.5 Todo es un Prototipo Académico con Datos Sintéticos

**Limitaciones Generales:**

```
❌ Datos de ejemplo no realistas
❌ Sin volumen de datos para testing de performance
❌ Sin casos extremos o edge cases
❌ Sin simulación de latencia de red
❌ Sin manejo de desconexiones
```

**Propósito:**

- Demostrar conceptos de seguridad
- Validar arquitectura
- Base para desarrollo real

---

## Mejoras Futuras

### 8.1 Integración con API REST

**Paso 1: Definir Endpoints**

```
BASE_URL: https://api.servidor.com/v1

Autenticación:
  POST /auth/login
  POST /auth/logout
  POST /auth/refresh

Inventario:
  GET    /bienes
  GET    /bienes/:codigo
  POST   /bienes/:codigo/revisar
  GET    /estadisticas
```

**Paso 2: Modelo de Cliente HTTP**

```dart
class ApiClient {
  final String baseUrl;
  final String? tokenAcceso;
  
  Future<Map> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Authorization': 'Bearer $tokenAcceso',
        'Content-Type': 'application/json',
      },
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      // Token expirado, renovar
      await refreshToken();
    }
    throw Exception('Error: ${response.statusCode}');
  }
}
```

**Paso 3: Reemplazar Servicios Simulados**

```dart
// De:
final _servicio = ServicioInventarioSimulado();

// A:
final _servicio = ServicioInventarioAPI(_apiClient);
```

### 8.2 Consumo HTTP

**Librerías Recomendadas:**

```
http: ^1.0.0          # HTTP básico
dio: ^5.0.0           # HTTP avanzado con interceptores
chopper: ^8.0.0       # Generación de código
retrofit: ^4.0.0      # Type-safe HTTP client
```

**Ejemplo con Dio:**

```dart
import 'package:dio/dio.dart';

final dio = Dio();

// Interceptor para agregar token
dio.interceptors.add(
  InterceptorsWrapper(
    onRequest: (options, handler) {
      options.headers['Authorization'] = 'Bearer $token';
      return handler.next(options);
    },
  ),
);

Future<Bien> buscarBien(String codigo) async {
  try {
    Response response = await dio.get('/bienes/$codigo');
    return Bien.fromJson(response.data);
  } catch (e) {
    throw Exception('Error: $e');
  }
}
```

### 8.3 Autenticación JWT

**Flujo Completo:**

```dart
class ServicioAutenticacion {
  String? _tokenAcceso;
  String? _tokenRefresh;
  
  Future<bool> iniciarSesion(String usuario, String contrasena) async {
    try {
      Response response = await dio.post('/auth/login', data: {
        'usuario': usuario,
        'contrasena': contrasena,
      });
      
      _tokenAcceso = response.data['access_token'];
      _tokenRefresh = response.data['refresh_token'];
      
      // Guardar en almacenamiento seguro
      await _guardarTokensSeguro();
      
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<void> renovarToken() async {
    try {
      Response response = await dio.post('/auth/refresh', data: {
        'refresh_token': _tokenRefresh,
      });
      
      _tokenAcceso = response.data['access_token'];
      await _guardarTokensSeguro();
    } catch (e) {
      // Token no válido, volver a login
      cerrarSesion();
    }
  }
  
  Future<void> cerrarSesion() async {
    await dio.post('/auth/logout');
    _tokenAcceso = null;
    _tokenRefresh = null;
    await _limpiarTokens();
  }
}
```

### 8.4 HTTPS

**Configuración:**

```dart
// Flutter utiliza HTTPS por defecto en producción
// Para desarrollo local con certificado auto-firmado:

import 'package:flutter/foundation.dart';

final dio = Dio();

if (!kReleaseMode) {
  // Desarrollo: permitir certificados no confiables (SOLO para testing)
  dio.httpClientAdapter = HttpClientAdapter()
    ..onHttpClientCreate = (HttpClient client) {
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };
}

// Producción: validar certificados siempre
```

### 8.5 Escaneo Real con Cámara

**Implementación:**

```dart
import 'package:camera/camera.dart';
import 'package:barcode_scan2/barcode_scan2.dart';

Future<void> iniciarEscaneoQR() async {
  try {
    var resultado = await BarcodeScanner.scan(
      options: ScanOptions(
        stringResultType: StringResultType.rawContent,
        restrictFormat: [BarcodeFormat.qr, BarcodeFormat.ean13],
      ),
    );
    
    if (!resultado.isCancelled) {
      String codigoEscaneado = resultado.rawContent;
      _procesarEscaneo(codigoEscaneado);
    }
  } catch (e) {
    print('Error: $e');
  }
}
```

**Permisos Necesarios:**

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.CAMERA" />
```

```swift
<!-- ios/Runner/Info.plist -->
<key>NSCameraUsageDescription</key>
<string>Acceso a cámara para escanear códigos de barras</string>
```

### 8.6 Almacenamiento Seguro

**Librerías:**

```
flutter_secure_storage: ^9.0.0  # iOS Keychain, Android Keystore
local_auth: ^2.0.0              # Biometría
```

**Uso:**

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final storage = FlutterSecureStorage();

// Guardar token de forma segura
await storage.write(
  key: 'jwt_token',
  value: tokenAcceso,
);

// Leer token
String? token = await storage.read(key: 'jwt_token');

// Eliminar
await storage.delete(key: 'jwt_token');
```

**Autenticación Biométrica:**

```dart
import 'package:local_auth/local_auth.dart';

final localAuth = LocalAuthentication();

bool puedeUsarBiometria = await localAuth.canCheckBiometrics;

bool autenticado = await localAuth.authenticate(
  localizedReason: 'Autentíquese para acceder',
  options: AuthenticationOptions(
    stickyAuth: true,
    biometricOnly: true,
  ),
);
```

### 8.7 Logs de Auditoría

**Implementación:**

```dart
class LogAuditoria {
  static Future<void> registrarAccion({
    required String usuario,
    required String accion,
    required String detalles,
    required DateTime timestamp,
  }) async {
    await dio.post('/logs/auditoria', data: {
      'usuario': usuario,
      'accion': accion,
      'detalles': detalles,
      'timestamp': timestamp.toIso8601String(),
      'dispositivo': _obtenerInfoDispositivo(),
      'ubicacion': _obtenerUbicacion(),
    });
  }
}

// Registrar operaciones críticas
await LogAuditoria.registrarAccion(
  usuario: usuario.usuario,
  accion: 'REVISAR_BIEN',
  detalles: 'Revisión de bien: BIE-001',
  timestamp: DateTime.now(),
);
```

**Información a Registrar:**

- Quién (usuario)
- Qué (acción)
- Cuándo (timestamp)
- Dónde (dispositivo, IP)
- Por qué (detalles, contexto)

---

## Conclusiones

### Resumen del Análisis

El módulo móvil del Sistema de Gestión de Inventario es un prototipo académico bien diseñado que demuestra:

1. **Seguridad:** Validación robusta, sanitización, lista blanca
2. **Arquitectura:** Separación de responsabilidades, patrón cliente-servidor
3. **Usabilidad:** Interfaz clara, mensajes seguros, control anti-duplicación
4. **Escalabilidad:** Servicios intercambiables, componentes reutilizables

### Aplicación de Conceptos Académicos

**Desarrollo de Software Seguro:**
- ✓ Validación de entrada
- ✓ Sanitización
- ✓ Lista blanca
- ✓ Fallo seguro
- ✓ Manejo seguro de errores
- ✓ OWASP Top 10

**Aplicaciones Distribuidas:**
- ✓ Cliente ligero
- ✓ Servicios centralizados
- ✓ Separación de responsabilidades
- ✓ Preparado para API REST

### Recomendaciones para Producción

1. Implementar API REST segura con HTTPS
2. Usar autenticación JWT con renovación de tokens
3. Integrar cámara real para escaneo de códigos
4. Implementar almacenamiento seguro de credenciales
5. Agregar logs de auditoría centralizados
6. Realizar testing exhaustivo de seguridad
7. Implementar versionamiento de API
8. Agregar sincronización offline-first

### Recursos Clave del Proyecto

- **Seguridad:** `validadores_seguridad.dart`, `sanitizador_entrada.dart`
- **Lógica:** `servicio_autenticacion_simulado.dart`, `servicio_inventario_simulado.dart`
- **Presentación:** Pantallas en `/lib/pantallas/`
- **Componentes:** Widgets en `/lib/widgets/`

---

**Documento Completo del Análisis Técnico del Módulo Móvil**  
*Año Académico 2025-2026*  
*Asignatura: Aplicaciones Distribuidas*

