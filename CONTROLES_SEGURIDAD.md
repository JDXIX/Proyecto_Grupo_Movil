# Referencia Rápida de Seguridad Implementada

## 📋 Checklist de Controles OWASP Top 10

### A1 - Injection (Inyección de Código)
✅ **Implementado**
- Lista blanca en códigos de bien: `^[A-Z0-9-]{3,20}$`
- Rechazo de caracteres especiales peligrosos
- Validación antes de procesar

```dart
// Ejemplo de rechazo
' OR '1'='1  → ❌ Rechazado
BIE-001      → ✅ Aceptado
```

### A2 - Broken Authentication
✅ **Implementado**
- Validación de usuario y contraseña locales
- Usuarios simulados (en producción usar OAuth/JWT)
- Sesión con singleton pattern

```dart
// Solo usuario válido:
- jordy / Movil2026 → ✅ Acceso
- admin / password  → ❌ Rechazado
```

### A3 - Sensitive Data Exposure
✅ **Parcialmente Implementado**
- Contraseña no se muestra en pantalla
- Errores no revelan información interna
- No se guarda contraseña en logs

### A5 - Broken Access Control
✅ **Implementado**
- No se puede registrar bien revisado dos veces
- Lógica centralizada en servicio

```dart
// Bien revisado:
bien.estadoRevision == EstadoRevision.revisado
→ No permite registrar nuevamente
```

## 🔒 Patrones de Seguridad Implementados

### 1. Sanitización

```dart
// Entrada del usuario:
usuario_input = "  BIE-001  "

// Después de sanitizar:
sanitizado = SanitizadorEntrada.normalizarCodigo(usuario_input)
// Resultado: "BIE-001"
```

**Operaciones:**
- `trim()` - Elimina espacios
- `toUpperCase()` - Normaliza mayúsculas

### 2. Validación con Lista Blanca

```dart
// Patrón permitido:
^[A-Z0-9-]{3,20}$

// Aceptados:
BIE-001, LAP-100, MON-200, TEC-400

// Rechazados:
be-001        (minúscula, no es [A-Z])
BIE--001      (doble guion)
BIE-001;      (punto y coma)
' OR '1'='1   (comilla y SQL)
alert('xss')  (comilla y paréntesis)
```

### 3. Fallo Seguro

```dart
// Bien está revisado:
if (bien.estadoRevision == EstadoRevision.revisado) {
  // ❌ Operación rechazada
  return 'Este bien ya fue revisado anteriormente.';
}

// Bien está pendiente:
bien.estadoRevision = EstadoRevision.revisado;
// ✅ Operación permitida
```

### 4. Mensajes Controlados

```dart
// ❌ NUNCA hacer esto:
"Usuario: $usuario no existe en base de datos SQL"
"Error interno: NullPointerException en BieneDAO"

// ✅ HACER esto:
"Credenciales inválidas. Verifique la información ingresada."
"Se presentó un problema. Intente nuevamente."
```

## 🚀 Flujo de Validación Implementado

### Búsqueda de Bien

```
Usuario escribe: "  ' OR '1'='1  "
         ↓
    Sanitizar
      (trim)
    "' OR '1'='1"
         ↓
    Validar Lista Blanca
    Patrón: [A-Z0-9-]{3,20}
         ↓
    ❌ NO CUMPLE
         ↓
    Mensaje seguro:
    "Entrada rechazada por no cumplir 
     el formato permitido."
```

## 📝 Capas Arquitectónicas

### Capa 1: Utilidades
```
sanitizador_entrada.dart      → Limpieza
validadores_seguridad.dart    → Validación
```

### Capa 2: Modelos
```
usuario.dart
bien.dart
resultado_validacion.dart     → Respuesta tipada
```

### Capa 3: Servicios
```
servicio_autenticacion_simulado.dart   → Lógica auth
servicio_inventario_simulado.dart      → Lógica negocio
```

### Capa 4: Presentación
```
pantallas/     → UI con validación
widgets/       → Componentes seguros
```

## 🧪 Casos de Ataque Bloqueados

### SQL Injection

| Input | Resultado |
|-------|-----------|
| `BIE-001` | ✅ Válido |
| `' OR '1'='1` | ❌ Rechazado |
| `'; DROP TABLE bienes;--` | ❌ Rechazado |
| `1 UNION SELECT * FROM usuarios` | ❌ Rechazado |

### XSS (Cross-Site Scripting)

| Input | Resultado |
|-------|-----------|
| `BIE-001` | ✅ Válido |
| `<script>alert('xss')</script>` | ❌ Rechazado |
| `alert('xss')` | ❌ Rechazado |
| `onerror="alert('xss')"` | ❌ Rechazado |

### Caracteres Especiales Peligrosos

| Input | Resultado |
|-------|-----------|
| `BIE-001` | ✅ Válido |
| `###@@@` | ❌ Rechazado |
| `BIE-001;` | ❌ Rechazado |
| `BIE-001"` | ❌ Rechazado |

## 💡 Principios Aplicados

### Principio 1: No Confiar en el Cliente
```
"Toda entrada es peligrosa hasta que se demuestre 
lo contrario."
```
- Validar SIEMPRE del lado del servidor
- Aunque el cliente valide

### Principio 2: Lista Blanca > Lista Negra
```
MALO:   reject(input) if contains(';','--','/*')
BUENO:  accept(input) if matches('^[A-Z0-9-]{3,20}$')
```

### Principio 3: Fallo Seguro
```
if (not_valid) {
  reject()  // ← Acción segura por defecto
}
```

### Principio 4: Separación de Responsabilidades
```
sanitizador_entrada  → Solo limpia (trim, toUpperCase)
validadores_seguridad → Solo valida (patrón, reglas)
servicios           → Solo aplica lógica de negocio
```

## 🎯 Para la Exposición Académica

**Puntos clave a destacar:**

1. **Validación es Multicaras**
   - Sanitización prepara la entrada
   - Validación decide si es segura
   - Servicio aplica lógica de negocio

2. **Lista Blanca es Segura**
   - Define qué SÍ permitir (restrictivo)
   - No qué NO permitir (permisivo)

3. **Errores Controlados**
   - No revela estructura interna
   - No ayuda a atacantes a explorar

4. **Centralización**
   - Fácil mantener reglas
   - Una fuente de verdad
   - Código reutilizable

5. **Demostrable y Defendible**
   - Código comentado
   - Casos de prueba incluidos
   - Menú de evidencias de seguridad

---

**Nota:** Este es un prototipo educativo. En producción se requiere:
- Autenticación con tokens seguros (JWT, OAuth)
- Cifrado de datos sensibles
- HTTPS para transporte
- Base de datos segura
- Logs de auditoría
- Testing de penetración regular
