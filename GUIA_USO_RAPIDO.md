# Guía de Uso Rápido - Sistema de Gestión de Inventario

## ▶️ Cómo Ejecutar

```bash
# 1. Abrir terminal en el directorio del proyecto
cd c:\Users\jordy\Desktop\Jordy_20256\7mo\Distribuidas\Proyecto

# 2. Obtener dependencias
flutter pub get

# 3. Ejecutar en emulador o dispositivo
flutter run

# O ejecutar en navegador (para pruebas rápidas):
flutter run -d chrome
```

---

## 👤 Pantalla 1: Login

**URL/Ubicación:** Pantalla inicial de la app

**Campos:**
- Usuario: `jordy`
- Contraseña: `Movil2026`

**Acciones:**
1. ✏️ Ingresa `jordy` en campo Usuario
2. ✏️ Ingresa `Movil2026` en campo Contraseña
3. 🔘 Presiona botón "Ingresar"

**Resultado esperado:**
- ✅ Acceso al menú principal
- ❌ Si falla: "Credenciales inválidas. Verifique la información ingresada."

**Reglas de Validación Visibles:**
- Usuario: 4-20 caracteres
- Contraseña: Mínimo 6 caracteres

---

## 🏠 Pantalla 2: Menú Principal

**Información Mostrada:**
- Nombre del usuario: Jordy Quimbita
- Rol: Revisor
- **Estadísticas:**
  - Total: 8 bienes
  - Revisados: 1 bien
  - Pendientes: 7 bienes

**Botones Disponibles:**
1. 🔍 **Buscar bien por código**
2. 📱 **Escaneo simulado**
3. 🔐 **Evidencias de seguridad**
4. 🚪 **Cerrar sesión**

**Tarjeta de Información:**
"Prototipo móvil con validación segura de entradas..."

---

## 🔍 Pantalla 3: Buscar Bien por Código

**Campo de Entrada:**
- Placeholder: "Ej: BIE-001"
- Formato esperado: 3-20 caracteres
- Caracteres permitidos: [A-Z0-9-]

### Caso de Prueba 1: ✅ Búsqueda Exitosa

**Entrada:** `BIE-001`
```
1. Ingresa: BIE-001
2. Presiona: Buscar
3. Resultado: ✅ Se navega a Detalle del Bien
```

### Caso de Prueba 2: ❌ Código No Encontrado

**Entrada:** `XXX-999`
```
1. Ingresa: XXX-999
2. Presiona: Buscar
3. Resultado: ❌ "El código del bien no fue encontrado en el inventario."
```

### Caso de Prueba 3: 🔒 Entrada Rechazada (Validación)

**Entrada:** `' OR '1'='1`
```
1. Ingresa: ' OR '1'='1
2. Presiona: Buscar
3. Resultado: 🔒 "Entrada rechazada por no cumplir el formato permitido."
```

**Explicación:** Este es un intento de SQL Injection.
La lista blanca rechaza comillas y espacios inválidos.

### Caso de Prueba 4: 🔒 Caracteres Inválidos

**Entrada:** `###@@@`
```
1. Ingresa: ###@@@
2. Presiona: Buscar
3. Resultado: 🔒 "Entrada rechazada por no cumplir el formato permitido."
```

---

## 📄 Pantalla 4: Detalle del Bien

**Información del Bien (si encontrado):**
- Código: BIE-001
- Código de Barras: 6921765432100
- Nombre: Computadora Portátil
- Descripción: Laptop HP EliteBook 15 pulgadas
- Responsable: Juan Pérez
- Ubicación: Oficina Principal
- Estado de Revisión: ⏳ Pendiente (o ✅ Revisado)
- Observación de Seguridad: Equipo sin daño aparente

### Sub-caso: Bien Pendiente

**Estado:** ⏳ Pendiente
```
1. Presiona: ✓ Registrar Revisión
2. Resultado: ✅ "Revisión registrada exitosamente."
3. Estado cambia a: ✅ Revisado
4. Contador de "Revisados" aumenta de 1 a 2
```

### Sub-caso: Bien ya Revisado

**Estado:** ✅ Revisado
```
1. Pantalla muestra: "Este bien ya ha sido revisado."
2. Botón "Registrar Revisión" deshabilitado
3. Si intenta registrar desde escaneo:
   Mensaje: "Este bien ya fue revisado anteriormente. 
             El contador no fue modificado."
```

**Seguridad Implementada:** Fallo seguro - un bien no puede registrarse dos veces.

---

## 📱 Pantalla 5: Escaneo Simulado

**Tipos de Botones:**

### ✓ Escaneos Válidos
```
1. "BIE-001" → Navega a detalle del bien
2. "LAP-100" → Navega a detalle del bien
3. "MON-200" → Navega a detalle del bien
```

### ✗ Escaneos Inválidos
```
1. "Código no existente" (XXX-999)
   Resultado: "Código no encontrado en el inventario."

2. "Caracteres inválidos" (###@@@)
   Resultado: "Entrada rechazada por no cumplir el formato permitido."
```

### 🔒 Intentos de Ataque (Bloqueados)
```
1. "SQL Injection: ' OR '1'='1"
   Resultado: 🔒 "Entrada rechazada por no cumplir el formato permitido."

2. "SQL: DROP TABLE bienes"
   Resultado: 🔒 "Entrada rechazada por no cumplir el formato permitido."

3. "XSS: alert('xss')"
   Resultado: 🔒 "Entrada rechazada por no cumplir el formato permitido."
```

**Explicación:** Todos los intentos de ataque son bloqueados por la validación
con lista blanca antes de procesar.

---

## 🔐 Pantalla 6: Evidencias de Seguridad

**Tarjetas de Información:**

### 1. Validación de Entrada
"Se valida tipo, longitud y formato de todos los datos
antes de procesarlos. No se confía en el cliente."

### 2. Sanitización de Entrada
"Se eliminan espacios innecesarios y se normaliza
el código a mayúsculas."

### 3. Lista Blanca
"Solo se permiten letras, números y guion en los
códigos de bienes."

### 4. Fallo Seguro
"Si un dato no cumple las reglas, no se registra
la revisión."

### 5. Manejo Seguro de Errores
"La app muestra mensajes controlados y no revela
información interna."

### 6. Control de Duplicados
"Un bien revisado no puede incrementar nuevamente
el contador."

### 7. OWASP Aplicado
Descripción de A1, A2, A3, A5 del Top 10

**Capas de Seguridad Listadas:**
1. Sanitizador de Entrada (sanitizador_entrada.dart)
2. Validadores con Lista Blanca (validadores_seguridad.dart)
3. Servicio de Inventario (Centraliza lógica)
4. Modelos de Datos (Tipado fuerte)
5. Pantallas Seguras (Validación antes de navegar)

---

## 🧪 Flujo Completo de Prueba Recomendado

### Prueba 1: Caso Exitoso
```
1. Login con jordy / Movil2026
   ✅ Acceso al menú
2. Menú muestra estadísticas correctas
   ✅ Total: 8, Revisados: 1, Pendientes: 7
3. Buscar BIE-001
   ✅ Se muestra detalle
4. Registrar revisión
   ✅ Mensaje: "Revisión registrada exitosamente."
5. Volver a menú
   ✅ Estadísticas actualizadas: Revisados: 2, Pendientes: 6
```

### Prueba 2: Intento de Duplicado
```
1. Desde escaneo simulado, escanear BIE-001 nuevamente
2. Si BIE-001 ya está revisado:
   ✅ Pantalla muestra: "Este bien ya fue revisado."
   ✅ Botón "Registrar Revisión" deshabilitado
```

### Prueba 3: Validación de Seguridad
```
1. Buscar bien
2. Ingresar: ' OR '1'='1
   ✅ Rechazado: "Entrada rechazada por no cumplir..."
3. Ingresar: BIE-001; DROP
   ✅ Rechazado: "Entrada rechazada por no cumplir..."
4. Ingresar: alert('xss')
   ✅ Rechazado: "Entrada rechazada por no cumplir..."
```

### Prueba 4: Escaneo Simulado
```
1. Menú principal → Escaneo simulado
2. Presionar botones de casos válidos
   ✅ Navega a detalle del bien
3. Presionar botones de intentos de ataque
   ✅ Muestra resultado rechazado
4. Presionar botones de códigos no existentes
   ✅ Muestra "No encontrado"
```

---

## 📊 Estadísticas de Bienes Iniciales

```
Total: 8
  ├─ BIE-001: Pendiente
  ├─ BIE-002: Pendiente
  ├─ BIE-003: Pendiente
  ├─ LAP-100: Pendiente
  ├─ MON-200: Pendiente
  ├─ IMP-300: ✅ Revisado
  ├─ TEC-400: Pendiente
  └─ MOU-500: Pendiente

Revisados: 1 (IMP-300)
Pendientes: 7
```

---

## 🚨 Errores Comunes y Soluciones

### Error: "Código no encontrado"
**Solución:** Verificar que el código existe en la lista.
Códigos válidos: BIE-001, BIE-002, BIE-003, LAP-100, MON-200, IMP-300, TEC-400, MOU-500

### Error: "Entrada rechazada por no cumplir..."
**Solución:** El código tiene caracteres no permitidos.
- ❌ Caracteres inválidos: ' " ; = / { } ( ) < >
- ✅ Caracteres válidos: [A-Z0-9-]

### Error: "Credenciales inválidas"
**Solución:** Verificar usuario y contraseña.
- Usuario: `jordy` (no `admin`, no `user`)
- Contraseña: `Movil2026` (sensible a mayúsculas)

---

## 📝 Notas para Exposición

**Puntos a destacar:**

1. **Validación Multicaras**
   - Primer paso: Sanitización (trim, uppercase)
   - Segundo paso: Validación (lista blanca)
   - Tercer paso: Lógica de negocio

2. **Lista Blanca en Acción**
   - Patrón: `^[A-Z0-9-]{3,20}$`
   - Solo se aceptan estos caracteres
   - Todo lo demás es automáticamente rechazado

3. **Fallo Seguro Demostrable**
   - Registrar BIE-001 como revisado
   - Intentar registrar nuevamente desde escaneo
   - Contador no aumenta: ✅ Protección funciona

4. **Errores Controlados**
   - La app NUNCA dice "usuario no existe"
   - NUNCA expone SQL o arquitectura interna
   - Siempre mensaje genérico y amigable

5. **Código Organizado**
   - Validadores centralizados
   - Servicios con lógica
   - Pantallas simples y claras
   - Fácil de auditar y mantener
