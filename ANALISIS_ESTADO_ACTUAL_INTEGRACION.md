# ANALISIS DE ESTADO ACTUAL DE LA INTEGRACIÓN

## 1. Resumen Ejecutivo
Este documento presenta el análisis técnico del estado de integración entre la aplicación móvil Flutter (`Proyecto`) y el backend ASP.NET Core (`SistemaInventarioAuditoria`). El cliente móvil ha recibido una implementación de servicios reales de comunicación con la API (JWT, API Client, modelos alineados con base de datos, visor de imágenes con bytes autenticados y persistencia local de cobertura). Sin embargo, el proyecto presenta actualmente **seis (6) errores de compilación críticos** distribuidos en la capa de interfaz y la configuración, los cuales bloquean tanto la ejecución de pruebas unitarias como la compilación del paquete APK final.

El backend no ha sido modificado y se encuentra en estado íntegro y funcional (limpio en Git). Todas las simulaciones de servicios han sido retiradas, pero persisten problemas específicos de tipado nulo en la configuración y discrepancias menores en los modelos visuales.

---

## 2. Fecha y Hora del Análisis
* **Fecha**: 30 de julio de 2026
* **Hora**: 08:45 AM (Hora local, GMT-5)

---

## 3. Workspace y Carpetas Inspeccionadas
* **Ruta de la Aplicación Móvil (Flutter)**: `c:\Users\jordy\Desktop\Jordy_20256\7mo\Distribuidas\Proyecto`
* **Ruta del Backend (ASP.NET Core)**: `c:\Users\jordy\Desktop\Jordy_20256\7mo\Distribuidas\SistemaInventarioAuditoria`

---

## 4. Fuentes Leídas
1. Código ejecutable C# en `SistemaInventarioAuditoria` (endpoints, handlers y filtros de seguridad).
2. Archivo `Actualizacion_Requerimientos.txt` (Instrucciones funcionales del ingeniero).
3. Archivo `99_REQUERIMIENTOS_FINALES_INTEGRACION_BACKEND_MOVIL.txt` (Especificación funcional y de precedencia).
4. Archivo `Repositorio_backend.txt` (Referencia del origen del backend).
5. Base de código Dart en `Proyecto` (lib y test).

---

## 5. Estado Git de Proyecto
* **Rama Actual**: `main`
* **Último Commit**: `ed04b7f` (Mensaje: "Integracion movil con backend en progreso")
* **Archivos modificados localmente**:
  * `android/app/build.gradle.kts` (Cambio en `minSdk = flutter.minSdkVersion` pendiente de confirmar o revertir).
* **Archivos no rastreados (Untracked)**: Ninguno.
* **Estado de cambios en staging**: Limpio (sin cambios agregados para commit).

---

## 6. Estado Git del Backend
* **Rama Actual**: `master`
* **Último Commit**: `0688997` (Merge pull request #33 de franciscodavidtoro/development)
* **Cambios locales**: Ninguno (repositorio completamente limpio, cumpliendo con la **Regla Innegociable** de solo lectura).

---

## 7. Inventario de Archivos Creados y Modificados
Todos los archivos creados durante el intento de integración anterior están integrados en el commit `ed04b7f`:

| Componente / Archivo | Tipo | Propósito |
|---|---|---|
| `lib/configuracion/configuracion_api.dart` | Modificado | Maneja la URL dinámica y la variable de entorno. |
| `lib/servicios/almacenamiento_configuracion.dart` | Nuevo | Guarda y lee la URL del backend en SharedPreferences. |
| `lib/servicios/almacenamiento_sesion.dart` | Nuevo | Almacena el JWT en Flutter Secure Storage. |
| `lib/servicios/almacenamiento_revision.dart` | Nuevo | Persistencia local de revisión física por usuario. |
| `lib/servicios/cliente_api.dart` | Nuevo | Cliente HTTP genérico con inyección de JWT y manejo de errores. |
| `lib/servicios/servicio_autenticacion_api.dart` | Nuevo | Autenticación real (Login y Registro) con la API. |
| `lib/servicios/servicio_elementos_api.dart` | Nuevo | Gestión del catálogo e inventario físico con la API. |
| `lib/servicios/servicio_usuarios_api.dart` | Nuevo | Servicio de usuarios con caché para nombres de custodios. |
| `lib/servicios/servicio_imagenes_api.dart` | Nuevo | Carga de fotos a `/api/imagenes` usando Multipart. |
| `lib/servicios/servicio_revisiones_api.dart` | Nuevo | Control del flujo de escaneo y finalización de auditorías. |
| `lib/widgets/visor_imagen_bien.dart` | Nuevo | Descarga de imágenes usando bytes HTTP autenticados. |
| `test/unit_test.dart` | Modificado | Pruebas unitarias de modelos, validaciones y mocks del cliente. |
| `test/widget_test.dart` | Modificado | Prueba de widget del login inicial con proveedores simulados. |

---

## 8. Análisis de los Últimos Cambios Parciales
Los últimos cambios del commit `ed04b7f` establecieron la arquitectura de integración real. Son correctos en diseño estructural, pero incompletos y con fallos de compilación puntuales debido a:
* **Falta de importaciones**: No se importó `EstadoRevisionLocal` en la pantalla de revisión.
* **Parámetros no coincidentes**: Se intentaron deshabilitar controles pasando `estaDeshabilitado` a `CampoSeguro`, el cual no acepta este parámetro.
* **Firmas de API obsoletas o incorrectas**: Se pasó una firma de callback con 3 parámetros a `errorBuilder` de `MobileScanner`, cuando este espera 2.
* **Tipografía**: Se llamó al getter `RutaImagen` con R mayúscula sobre `Elemento` en vez de `rutaImagen` en la vista de detalle.
* **Componentes de Flutter incorrectos**: Uso de `onPressed` en un `ListTile` en lugar de `onTap`.

---

## 9. Arquitectura Flutter Actual
El proyecto móvil se organiza en capas limpias y aisladas:
1. **Presentación (Pantallas)**: Vistas independientes para Login, Registro, Menú Principal, Búsqueda de Bienes, Detalle de Bien, Revisión Física, Escáner con Cámara y Configuración del Servidor.
2. **Gestión de Estado**: Uso de `Provider` de Flutter para inyectar instancias de servicios de negocio de forma global.
3. **Servicios de Aplicación**: Clases encapsuladas (`ServicioAutenticacionApi`, `ServicioElementosApi`, `ServicioRevisionesApi`, `ServicioUsuariosApi`, `ServicioImagenesApi`) que interactúan directamente con el backend a través del cliente HTTP.
4. **Capa de Red**: Un cliente HTTP centralizado (`ClienteApi`) que maneja las cabeceras comunes, el Bearer Token, los timeouts y la decodificación.
5. **Persistencia local**:
   * **Segura**: `FlutterSecureStorage` para resguardar el JWT.
   * **No Sensible**: `SharedPreferences` para la URL base y el progreso temporal del escaneo.
6. **Utilidades**: Funciones para validar cédula ecuatoriana (Algoritmo Módulo 10), normalización de códigos y control de inyecciones maliciosas.

---

## 10. Contratos Reales del Backend
Tras inspeccionar el código del backend en `SistemaInventarioAuditoria`, se determinan los siguientes contratos:

* **Autenticación**:
  * `POST /api/auth/registro`: Recibe un cuerpo con `Cedula`, `Nombre`, `Email`, `Password`. Retorna un `201 Created` con JSON `{ "mensaje": "..." }`. Valida cédula módulo 10, email por regex y fuerza complejidad de contraseña. El primer usuario registrado es asignado como rol `Admin`.
  * `POST /api/auth/login`: Recibe `Email` y `Password`. Retorna un `200 OK` con JSON `{ "token": "JWT" }`. Bloquea la cuenta con un código HTTP `429 Too Many Requests` tras 5 intentos fallidos en un lapso temporal (bloqueo en memoria por 5 minutos).
* **Elementos (Bienes)**:
  * `GET /api/elementos`: Requiere autenticación. Devuelve una lista de DTO `GetElementosResponse` con campos: `id`, `codigoBien`, `nombreBien`, `serie`, `modelo`, `marcaRazaOtros`, `ubicacion`, `rutaImagen`, `usuarioIdPropietario`.
  * `POST /api/elementos`: Requiere autenticación. Recibe `CodigoBien`, `NombreBien`, `Serie`, `Modelo`, `MarcaRazaOtros`, `Ubicacion`, `RutaImagen`. Asigna el propietario como el ID del usuario en el token.
* **Imágenes**:
  * `POST /api/imagenes`: Requiere autenticación. Recibe un archivo adjunto mediante multipart/form-data. El nombre exacto de la clave del archivo debe ser `Archivo`. Límite de tamaño: `5 MB`. Retorna un `201 Created` con `{ "id": "GUID" }`.
  * `GET /api/imagenes/{id}`: Requiere autenticación. Retorna directamente el contenido binario (archivo) de la imagen.
* **Revisiones**:
  * `POST /api/revisiones`: Requiere autenticación. Crea una sesión de auditoría con estado inicial `EnCurso`. Retorna `{ "id": "GUID" }`.
  * `POST /api/revisiones/{id}/escanear`: Requiere autenticación. Envía `{ "codigoBien": "..." }`. Retorna `200 OK` con cuerpo vacío si es exitoso, `404 NotFound` si el bien no existe en el catálogo, y `409 Conflict` si ya fue escaneado en esta sesión.
  * `POST /api/revisiones/{id}/finalizar`: Requiere autenticación. Retorna `{ "id": "...", "estado": "Completada/Incompleta", "elementosFaltantes": N }`.

---

## 11. Matriz Completa de Cumplimiento

| Requisito / Control | Estado | Clasificación | Observaciones |
|---|---|---|---|
| URL configurable con protocolo, host y puerto | Implementado | **Parcial** | Falta resolver error de compilación en `configuracion_api.dart`. |
| GET /api/health para diagnóstico | Implementado | **Correcto** | Se consume en la pantalla de configuración del servidor. |
| Registro de usuario real (Sin rol) | Implementado | **Parcial** | Bloqueado por error en `ListTile(onPressed)`. |
| Login real con JWT y Bearer | Implementado | **Parcial** | Bloqueado por error de parámetro en `CampoSeguro`. |
| Manejo de 401 y redirección segura | Implementado | **Correcto** | Resuelto centralizadamente en `ClienteApi`. |
| Distinción de roles Admin/User | Implementado | **Correcto** | Evaluado desde los claims decodificados en el JWT. |
| Navegación protegida para Admin | Implementado | **Correcto** | Botón para agregar bienes oculto a usuarios estándar. |
| Consulta exacta de bien por código | Implementado | **Parcial** | Bloqueado por el getter erróneo `RutaImagen` en detalle. |
| Carga de responsable / custodio real | Implementado | **Correcto** | Usando resolución por API con caché en memoria. |
| Visualización de imagen con token | Implementado | **Correcto** | Implementado en `VisorImagenBien` mediante obtención de bytes. |
| Modo consulta e informe separado | Implementado | **Correcto** | Sin elementos interactivos de revisión en la búsqueda. |
| Control y creación de revisiones | Implementado | **Parcial** | Bloqueado por error de importación en `pantalla_revision.dart`. |
| Entrada manual y escaneo real | Implementado | **Parcial** | `MobileScanner` tiene error en callback de `errorBuilder`. |
| Respuestas HTTP controladas | Implementado | **Correcto** | Mapeadas a excepciones específicas y mensajes amigables. |
| Prevención de escaneos duplicados | Implementado | **Correcto** | Mediante el control local del Set y del error 409 Conflict. |
| Persistencia local del progreso | Implementado | **Correcto** | Guardado estructurado por `usuarioId` en SharedPreferences. |
| Finalización y resumen de sesión | Implementado | **Correcto** | Mapea las respuestas de Completada/Incompleta del servidor. |
| Carga multipart a `/api/imagenes` | Implementado | **Correcto** | Utiliza el nombre de campo `Archivo` y valida extensiones/tamaño. |
| Creación de bienes por administrador | Implementado | **Parcial** | Bloqueado por error de ListTile. |
| Permisos de red e infraestructura debug | Implementado | **Correcto** | Permite cleartext únicamente en configuración de desarrollo. |

---

## 12. Resultados de `flutter doctor`
* **Canal**: Stable `3.41.7`
* **Dart SDK**: `3.11.5`
* **Dispositivos conectados**: 3 (Windows, Chrome, Edge).
* **Diagnóstico**: Exitoso (únicamente falta configurar componentes de Visual Studio para C++ que son opcionales para compilación de escritorio, no afectando el desarrollo Android).

---

## 13. Resultados de `flutter pub get`
* **Resultado**: Exitoso. Las dependencias (`http`, `flutter_secure_storage`, `shared_preferences`, `mobile_scanner`, `image_picker`, `provider`) se resolvieron e instalaron correctamente en sus versiones compatibles.

---

## 14. Resultados de `dart format`
* **Resultado**: Exitoso. La ejecución de `dart format --output=none --set-exit-if-changed .` retornó un código de salida `0`, indicando que el 100% de los archivos Dart en `lib` y `test` cumplen con el formato estándar de la comunidad.

---

## 15. Resultados de `flutter analyze`
El análisis estático falló con **65 advertencias/errores**, de los cuales los más relevantes son:
1. `lib/pantallas/pantalla_detalle_bien.dart` (línea 59): `RutaImagen` no está definido para `Elemento`.
2. `lib/pantallas/pantalla_escaner.dart` (línea 163): Argumento incorrecto para `errorBuilder` de `MobileScanner`.
3. `lib/pantallas/pantalla_login.dart` (líneas 203, 220): El parámetro `estaDeshabilitado` no está definido en `CampoSeguro`.
4. `lib/pantallas/pantalla_revision.dart` (línea 354): Falta definición del tipo `EstadoRevisionLocal` (falta importación).

---

## 16. Resultados de `flutter test`
Las pruebas unitarias fallaron al compilar debido a los mismos problemas de análisis estático del código de la aplicación. Específicamente, el compilador kernel no pudo generar la instantánea de prueba por errores en:
* `lib/configuracion/configuracion_api.dart` (líneas 34, 35).
* `lib/pantallas/pantalla_revision.dart` (línea 354).
* `lib/pantallas/pantalla_agregar_bien.dart` (líneas 88, 96).

---

## 17. Resultados de `flutter build apk --debug`
* **Resultado**: **Fallo de Compilación**.
* **Error**: La tarea de Gradle `:app:compileFlutterBuildDebug` falló con un código de retorno no nulo `1` debido a los errores sintácticos e importaciones rotas detallados en el punto 15. No se generó el APK.

---

## 18. Dispositivos Android Disponibles
* Pixel 7 Pro (Emulador Android AVD registrado).

---

## 19. Simulaciones Ristras (Legacy Code)
* `lib/modelos/bien.dart`: Contiene la definición del modelo antiguo de bienes (`Bien`), con campos como `observacionSeguridad` y el enumerado `EstadoRevision`. No se utiliza en ninguna parte activa del código actual. Debe eliminarse para limpiar la base de código.
* No se encontraron endpoints hardcodeados, credenciales estáticas ni simulaciones activas de backend en el código de producción.

---

## 20. Problemas Bloqueantes (Compilación y Ejecución)
1. **Configuración de API (`configuracion_api.dart`)**: La variable `_urlCompilacion` de tipo `String?` es accedida sin comprobar nulos correctamente en `_urlCompilacion.isNotEmpty` y `_normalizarUrl(_urlCompilacion)`.
2. **Definición de ListTile (`pantalla_agregar_bien.dart`)**: El uso de `onPressed` en lugar de `onTap` bloquea la compilación de la pantalla para agregar bienes.
3. **Importación faltante (`pantalla_revision.dart`)**: Ausencia de la importación del modelo de estado local, causando el error de clase no definida `EstadoRevisionLocal`.
4. **Firma de ErrorBuilder (`pantalla_escaner.dart`)**: La firma del callback de error para `MobileScanner` no coincide con la esperada por la versión de la librería (acepta 2 parámetros en lugar de 3).
5. **Propiedades de Elemento (`pantalla_detalle_bien.dart`)**: Intento de lectura de `RutaImagen` en lugar del campo real `rutaImagen`.
6. **Atributo Inexistente (`pantalla_login.dart`)**: Llamadas a `CampoSeguro` con el argumento `estaDeshabilitado`, el cual no está soportado en la definición del widget.

---

## 21. Problemas Funcionales
* La pantalla `AgregarBien` no declara la dependencia de `mime` de forma explícita, aunque la librería ya está resuelta en `pubspec.lock`.
* Falta incluir el soporte real para deshabilitar campos de texto cuando el servidor no esté configurado o la petición esté en curso (agregar propiedad `estaDeshabilitado` al Widget `CampoSeguro`).

---

## 22. Problemas de Seguridad
* No se detectaron problemas de inyección o almacenamiento inseguro. La sanitización mediante trim y el rechazo por lista blanca `^[A-Z0-9-]{3,20}$` previenen ataques a la base de datos de manera correcta. El JWT está correctamente configurado para almacenarse en el llavero seguro (`flutter_secure_storage`).

---

## 23. Problemas de Integración
* Discrepancia sintáctica entre la respuesta de subida de imagen (`POST /api/imagenes` retorna GUID en propiedad `id`) y el almacenamiento en base de datos (`POST /api/elementos` espera `rutaImagen` como la ruta relativa `/api/imagenes/GUID`). El código actual lo maneja bien, pero debe ser verificado en la ejecución final.

---

## 24. Riesgos y Contradicciones
* La base de datos del backend se ejecuta en memoria (`InventarioDbMock`) en el entorno de desarrollo. Esto significa que si el servidor del backend se apaga, todas las revisiones en curso y usuarios creados se pierden. El cliente móvil debe ser capaz de recuperarse de un error 400/404 limpiando el estado de la revisión local obsoleta sin lanzar un fallo general de la app.

---

## 25. Archivos que Requieren Corrección

1. [configuracion_api.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/configuracion/configuracion_api.dart): Corregir la validación de nulos sobre `_urlCompilacion`.
2. [campo_seguro.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/widgets/campo_seguro.dart): Incorporar el parámetro opcional `estaDeshabilitado` y pasarlo al `TextFormField` interno.
3. [pantalla_login.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/pantallas/pantalla_login.dart): Utilizar el parámetro habilitado en `CampoSeguro` (resuelve errores de compilación de login).
4. [pantalla_revision.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/pantallas/pantalla_revision.dart): Agregar la importación `import '../modelos/estado_revision_local.dart';`.
5. [pantalla_agregar_bien.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/pantallas/pantalla_agregar_bien.dart): Cambiar los parámetros `onPressed` de los `ListTile` a `onTap`.
6. [pantalla_detalle_bien.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/pantallas/pantalla_detalle_bien.dart): Cambiar `elemento.RutaImagen` a `elemento.rutaImagen`.
7. [pantalla_escaner.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/pantallas/pantalla_escaner.dart): Remover el parámetro `child` de la firma de la función callback en `errorBuilder`.
8. [bien.dart](file:///c:/Users/jordy/Desktop/Jordy_20256/7mo/Distribuidas/Proyecto/lib/modelos/bien.dart): Eliminar este archivo obsoleto.

---

## 26. Plan de Trabajo Priorizado
1. **Fase 1: Corrección de compilación**: Modificar los archivos descritos en el punto 25 para lograr que `flutter analyze` pase sin errores.
2. **Fase 2: Verificación de Pruebas Unitarias**: Ejecutar y corregir `flutter test` hasta lograr cobertura y éxito total en los mocks.
3. **Fase 3: Construcción de APK**: Ejecutar `flutter build apk --debug` para comprobar el empaquetado.
4. **Fase 4: Pruebas Funcionales con Emulador**: Ejecutar la app contra el backend activo en red local (o emulador), probando el flujo completo de inicio de sesión, escaneo, imágenes y finalización de la auditoría.
5. **Fase 5: Documentación de Cierre**: Generación del informe de integración final.

---

## 27. Criterios Verificables de Finalización
* **Prueba Estática**: `flutter analyze` retorna cero errores y cero advertencias críticas.
* **Prueba de Calidad**: `flutter test` pasa exitosamente.
* **Prueba de Construcción**: `flutter build apk --debug` genera el archivo APK en `build/app/outputs/flutter-apk/app-debug.apk` sin interrupciones.
* **Prueba Dinámica**: Flujo de inicio de sesión, consulta de bien con foto cargada, flujo de escaneo duplicado (409) y finalización (Completada/Incompleta) probados y funcionales contra el backend activo.

---

## 28. Confirmación Explícita de que el Backend NO fue Modificado
Se confirma formalmente que el backend localizado en `SistemaInventarioAuditoria` **no ha sufrido ninguna alteración**. El comando `git status` sobre este directorio permanece completamente limpio e intacto.
