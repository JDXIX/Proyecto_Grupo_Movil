# 🔧 Instrucciones de Compilación y Ejecución

## Quick Start

```bash
# 1. Navegar al proyecto
cd "c:\Users\jordy\Desktop\Jordy_20256\7mo\Distribuidas\Proyecto"

# 2. Obtener dependencias
flutter pub get

# 3. Ejecutar en debug
flutter run

# 4. Si desea ejecutar en navegador (Web)
flutter run -d chrome

# 5. Si desea compilar para Android
flutter build apk --release

# 6. Si desea compilar para iOS
flutter build ios --release
```

---

## ✅ Verificación Pre-Compilación

### 1. Verificar Flutter
```bash
flutter --version
```
Resultado esperado: Flutter 3.11.5+

### 2. Verificar Dart
```bash
dart --version
```
Resultado esperado: Dart 3.11+

### 3. Verificar Dispositivos
```bash
flutter devices
```
Debe mostrar al menos un emulador o dispositivo disponible.

---

## 🏃 Ejecución Paso a Paso

### Opción 1: Ejecutar en Emulador Android

```bash
# 1. Iniciar emulador (si no está corriendo)
flutter emulators --launch Pixel_5_API_31

# 2. Esperar a que inicie el emulador (2-3 minutos)

# 3. Ejecutar la aplicación
flutter run

# 4. Ver logs en tiempo real
flutter run -v
```

### Opción 2: Ejecutar en Dispositivo Físico

```bash
# 1. Conectar dispositivo Android por USB
# 2. Habilitar "Depuración USB" en el dispositivo
# 3. Verificar que aparece en flutter devices
flutter devices

# 4. Ejecutar
flutter run
```

### Opción 3: Ejecutar en Navegador Chrome (Más Rápido)

```bash
# 1. Ejecutar en navegador
flutter run -d chrome

# 2. Abre automáticamente en http://localhost:57029
```

### Opción 4: Ejecutar en Windows Desktop

```bash
# 1. Verificar que Windows desktop está habilitado
flutter config --enable-windows-desktop

# 2. Ejecutar
flutter run -d windows
```

---

## 📋 Solución de Problemas Comunes

### Problema 1: "Flutter command not found"
**Solución:**
```bash
# Agregue Flutter al PATH
# En PowerShell como Administrador:
$env:Path += ";C:\flutter\bin"

# O configure permanentemente en variables de entorno
```

### Problema 2: "No emulator found"
**Solución:**
```bash
# Ver emuladores disponibles
flutter emulators

# Listar AVDs
emulator -list-avds

# Iniciar específico
emulator -avd Pixel_5_API_31
```

### Problema 3: "Gradle error"
**Solución:**
```bash
# Limpiar build
flutter clean

# Obtener dependencias nuevamente
flutter pub get

# Intentar compilar
flutter run -v
```

### Problema 4: "Dependency conflicts"
**Solución:**
```bash
# Limpiar pubspec.lock
rm pubspec.lock

# Obtener dependencias
flutter pub get

# Resolver conflictos
flutter pub upgrade
```

### Problema 5: "Android SDK not found"
**Solución:**
```bash
# Configurar SDK
flutter config --android-sdk /path/to/android/sdk

# O instalar Android SDK
flutter doctor --android-licenses
```

---

## 🧪 Ejecutar Pruebas

### Pruebas de Widget
```bash
# Ejecutar todas las pruebas
flutter test

# Ejecutar pruebas específicas
flutter test test/widget_test.dart

# Pruebas con cobertura
flutter test --coverage
```

### Análisis de Código
```bash
# Analizar código Dart
flutter analyze

# Verificar formato
flutter format --set-exit-if-changed lib/

# Lint con reglas personalizadas
dart analyze lib/
```

---

## 📦 Compilación para Producción

### Android APK
```bash
# Compilar APK release
flutter build apk --release

# Ubicación: build/app/outputs/flutter-apk/app-release.apk

# Compilar por arquitectura (menor tamaño)
flutter build apk --split-per-abi
```

### Android App Bundle
```bash
# Para Google Play
flutter build appbundle --release

# Ubicación: build/app/outputs/bundle/release/app-release.aab
```

### iOS
```bash
# Compilar para iOS
flutter build ios --release

# Ubicación: build/ios/iphoneos/Runner.app
```

### Web
```bash
# Compilar para web
flutter build web

# Ubicación: build/web/
```

### Windows Desktop
```bash
# Compilar para Windows
flutter build windows --release

# Ubicación: build/windows/runner/Release/
```

---

## 🐛 Debugging

### Modo Debug Verbose
```bash
flutter run -v
```
Muestra todos los logs y pasos de compilación.

### Conectarse a Debugger
```bash
# En VS Code
# 1. Presionar F5 o Ctrl+F5
# 2. Seleccionar Flutter
# 3. Se abrirá en modo debug

# En Android Studio
# 1. Run → Debug 'main.dart'
# 2. O presionar Shift+F9
```

### Debugger en Línea
```bash
# Una vez que la app está corriendo en debug
flutter attach

# Permite tomar control del debugger de una sesión existente
```

### Hot Reload vs Hot Restart
```bash
# Hot Reload (preserva estado)
# En terminal: r
flutter run → presionar: r

# Hot Restart (reinicia todo)
# En terminal: R
flutter run → presionar: R
```

---

## 📊 Reporte de Performance

```bash
# Ejecutar con profiler
flutter run --profile

# Generar reporte de rendimiento
flutter run --trace-startup

# Analizar rendimiento
flutter analyze lib/
```

---

## 📱 Emulador Android Configuración

### Crear Emulador
```bash
# Usar AVD Manager
flutter emulators --launch <emulator_name>

# O desde Android Studio
# Tools → Device Manager → Create Device
```

### Emuladores Recomendados para Pruebas
- Pixel 5 API 31 (Android 12)
- Pixel 5 API 32 (Android 12L)
- Pixel 4 API 30 (Android 11)

### Aumentar Performance del Emulador
```bash
# En Android Studio:
# 1. Device Manager
# 2. Emulator Settings
# 3. Advanced → CPU Cores: 4
# 4. RAM: 4GB
# 5. Graphics: Hardware
```

---

## 🎯 Checklist Pre-Exposición

- ✅ Flutter instalado y actualizado
- ✅ Proyecto compila sin errores
- ✅ Emulador/dispositivo disponible
- ✅ Credenciales de prueba listas (jordy/Movil2026)
- ✅ Bienes de prueba disponibles (BIE-001, etc)
- ✅ Hot reload funciona
- ✅ Pantallas se cargan rápido
- ✅ No hay logs de error en consola
- ✅ Validación de seguridad funciona
- ✅ Casos de prueba demostrados

---

## 📞 Comandos Útiles Resumidos

```bash
# Básicos
flutter pub get          # Descargar dependencias
flutter run             # Ejecutar en debug
flutter build apk       # Compilar para Android

# Debug
flutter run -v          # Modo verbose
flutter analyze         # Analizar código
flutter test           # Ejecutar pruebas

# Limpieza
flutter clean          # Limpiar builds
flutter pub upgrade    # Actualizar dependencias

# Información
flutter doctor         # Ver estado del sistema
flutter devices        # Listar dispositivos
flutter emulators      # Listar emuladores
```

---

## ⚙️ Configuración del Proyecto

El proyecto ya está configurado con:
- ✅ `flutter pub get` ejecutado
- ✅ Dependencias mínimas (solo Flutter)
- ✅ Material 3 activado
- ✅ Null safety habilitado
- ✅ Android targetSdkVersion: 33
- ✅ iOS targetVersion: 12.0+

---

## 🚀 Pipeline de Compilación Automatizado

Si desea automatizar compilaciones:

```bash
# Crear script compilar.bat (Windows)
@echo off
cd "c:\Users\jordy\Desktop\Jordy_20256\7mo\Distribuidas\Proyecto"
flutter clean
flutter pub get
flutter build apk --release
echo Compilación completada.
pause
```

```bash
# O compilar.sh (Mac/Linux)
#!/bin/bash
cd "c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto"
flutter clean
flutter pub get
flutter build apk --release
echo "Compilación completada."
```

---

**Nota:** Para cualquier problema específico, ejecute `flutter doctor -v` para ver diagnóstico completo del sistema.
