# Sistema de Inventario y Auditoría de Bienes – Módulo Móvil Flutter

## Asignatura
31473 - Aplicaciones Distribuidas

## Módulo
Módulo móvil Flutter para un sistema distribuido de gestión de inventario y auditoría de bienes

## Integrantes
- Nayely Camalli
- Marlon Chacón
- Jordy Quimbita
- Lisbeth Yupangui

## Docente
Ing. Edwin Oswaldo Chasiquiza Molina, Mgtr.

## Año
2026

## Estado general del proyecto
Este repositorio contiene el _módulo móvil_ Android desarrollado en Flutter. La aplicación consume un backend real ASP.NET Core usando JWT, administración de roles, servicios REST y persistencia local de configuración y revisiones. El backend pertenece a otro grupo y no se modifica en este proyecto.

## Tabla de contenido
- [Antecedentes](#antecedentes)
- [Introducción](#introducción)
- [Objetivo general](#objetivo-general)
- [Objetivos específicos](#objetivos-específicos)
- [Alcance del módulo móvil](#alcance-del-módulo-móvil)
- [Arquitectura distribuida](#arquitectura-distribuida)
- [Integración con el backend](#integración-con-el-backend)
- [Tecnologías utilizadas](#tecnologías-utilizadas)
- [Dependencias Flutter](#dependencias-flutter)
- [Estructura de carpetas](#estructura-de-carpetas)
- [Explicación de los archivos principales](#explicación-de-los-archivos-principales)
- [Configuración dinámica del servidor](#configuración-dinámica-del-servidor)
- [Diferencias de conexión según el entorno](#diferencias-de-conexión-según-el-entorno)
- [Verificación de conectividad](#verificación-de-conectividad)
- [Autenticación y sesión](#autenticación-y-sesión)
- [Roles y autorización](#roles-y-autorización)
- [Consulta informativa de bienes](#consulta-informativa-de-bienes)
- [Visualización del responsable](#visualización-del-responsable)
- [Gestión de imágenes](#gestión-de-imágenes)
- [Agregar bien](#agregar-bien)
- [Revisión de bienes](#revisión-de-bienes)
- [Escaneo real mediante cámara](#escaneo-real-mediante-cámara)
- [Control de duplicados](#control-de-duplicados)
- [Contadores](#contadores)
- [Persistencia local de revisión](#persistencia-local-de-revisión)
- [Finalización de revisión](#finalización-de-revisión)
- [Contratos de la API](#contratos-de-la-api)
- [Códigos HTTP manejados](#códigos-http-manejados)
- [Validación y sanitización](#validación-y-sanitización)
- [Seguridad](#seguridad)
- [Configuración Android](#configuración-android)
- [Instalación del proyecto](#instalación-del-proyecto)
- [Ejecución en emulador](#ejecución-en-emulador)
- [Ejecución en teléfono físico](#ejecución-en-teléfono-físico)
- [Ejecución del backend para integración](#ejecución-del-backend-para-integración)
- [Pruebas realizadas](#pruebas-realizadas)
- [Comandos de verificación](#comandos-de-verificación)
- [Plan de pruebas funcionales](#plan-de-pruebas-funcionales)
- [Matriz de cumplimiento](#matriz-de-cumplimiento)
- [Limitaciones reales](#limitaciones-reales)
- [Solución de problemas frecuentes](#solución-de-problemas-frecuentes)
- [Evidencias recomendadas para el informe](#evidencias-recomendadas-para-el-informe)
- [Relación con Aplicaciones Distribuidas](#relación-con-aplicaciones-distribuidas)
- [Flujo completo de extremo a extremo](#flujo-completo-de-extremo-a-extremo)
- [Estado actual](#estado-actual)
- [Conclusiones](#conclusiones)
- [Recomendaciones](#recomendaciones)
- [Referencias](#referencias)

## Antecedentes
El Sistema de Inventario y Auditoría de Bienes es una solución distribuida para la gestión y control de activos. En este proyecto, el equipo desarrolla únicamente el módulo móvil Android en Flutter, mientras que el backend ASP.NET Core es responsabilidad de otro grupo.

El desarrollo actual evolucionó desde prototipos iniciales hacia una integración real con servicios existentes. El enfoque central ha sido adaptar la aplicación móvil a los contratos ya implementados por el backend, sin modificar ninguna API ni el servidor.

El backend funciona como autoridad final para:
- autenticación y autorización;
- persistencia de datos;
- revisiones y estado de auditoría;
- gestión de imágenes;
- definición de roles.

## Introducción
La aplicación móvil es un cliente Flutter Android que se conecta a una API REST ASP.NET Core. Su responsabilidad es presentar la interfaz, validar entradas, gestionar el estado local, orquestar el flujo de auditoría y transmitir solicitudes al backend.

La separación principal es:
- Interfaz Flutter: pantallas de login, registro, búsqueda, revisión y configuración.
- Validación: validadores y sanitizadores locales.
- Servicios de aplicación: clases que usan `ClienteApi` para ejecutar llamadas HTTP.
- Cliente HTTP: construye la URL base, agrega JWT y maneja errores.
- API REST: el backend consume solicitudes con autenticación y responde con JSON o bytes de imagen.
- Lógica central: reside en los servicios y en la coordinación de `Provider`.
- Persistencia: el backend persiste los datos de inventario y revisiones, mientras que la app persiste solo configuración y estado de sesión/revisión local.

## Objetivo general
Desarrollar un cliente Android en Flutter que integre de forma segura con un backend ASP.NET Core existente, utilizando autenticación JWT, consulta de bienes, gestión de revisión física, captura real mediante cámara, roles diferenciados y almacenamiento local de configuración y estado de auditoría.

## Objetivos específicos
- Permitir configurar dinámicamente el servidor backend.
- Registrar usuarios y iniciar sesión con correo y contraseña.
- Almacenar el token JWT de forma segura con `flutter_secure_storage`.
- Consultar bienes reales por `codigoBien` y mostrar sus datos.
- Resolver y mostrar el responsable asociado al bien.
- Cargar imágenes protegidas mediante JWT desde el backend.
- Crear y continuar revisiones de auditoría.
- Admitir ingreso manual y escaneo real con cámara.
- Controlar duplicados de lectura localmente y mediante el backend.
- Mantener contadores de total, revisados y pendientes.
- Persistir el avance de revisión localmente con `SharedPreferences`.
- Finalizar revisiones y obtener el resultado del backend.
- Permitir a un Admin agregar bienes con fotografía.
- Manejar errores HTTP, pérdida de conectividad y timeouts.

## Alcance del módulo móvil
### Lo que sí realiza
- Configuración dinámica del backend.
- Registro de usuarios.
- Inicio de sesión con email y contraseña.
- Gestiona sesión con JWT.
- Distingue roles `Admin` y `User`.
- Consulta bienes por `codigoBien`.
- Muestra responsable real del bien.
- Descarga imágenes protegidas.
- Crea o continua una revisión activa.
- Permite ingreso manual durante revisión.
- Usa cámara real con `mobile_scanner`.
- Controla duplicados y evita doble envío.
- Mantiene contadores de revisión.
- Persiste localmente el avance de la revisión.
- Finaliza revisiones con el backend.
- Permite al Admin agregar bienes con fotografía.
- Maneja errores HTTP y pérdida de red.

### Lo que no corresponde al grupo móvil
- Modificar el backend.
- Administrar SQL Server.
- Migraciones de Entity Framework.
- Cambios en DTO del servidor.
- Cambios en endpoints existentes.
- Configuración de JWT en el servidor.
- Desarrollo del módulo web.
- Importación o exportación masiva si no está implementada.
- Conexión directa a la base de datos.

## Arquitectura distribuida
```mermaid
flowchart TD
  A[Cliente Android Flutter]
  B[Presentación y UI]
  C[Gestión de estado y validación]
  D[Servicios de aplicación]
  E[Cliente HTTP con JWT]
  F[API REST ASP.NET Core]
  G[Entity Framework Core]
  H[Persistencia del backend]

  A --> B --> C --> D --> E --> F --> G --> H
  F --> H
```

### Capas explicadas
- Presentación: pantallas y widgets de Flutter.
- Gestión de estado: `Provider` inyecta servicios y notifica cambios.
- Validación y sanitización: reglas locales para datos de usuario, códigos y formularios.
- Servicios de aplicación: encapsulan la lógica de negocio y consumen el cliente HTTP.
- Cliente HTTP: agrega URL dinámica y Bearer Token, normaliza JSON y gestiona timeouts.
- API REST: backend ASP.NET Core es la autoridad de datos.
- Persistencia backend: el servidor almacena inventario, usuarios, imágenes y revisiones.

## Integración con el backend
La aplicación construye la URL base con `ConfiguracionApi`:
- almacena la URL en `SharedPreferences`.
- lee variable de compilación `--dart-define=API_BASE_URL` si no existe URL guardada.
- no usa valores peligrosos de `localhost`, `127.0.0.1` o `10.0.2.2` en código de producción.

Las solicitudes HTTP se realizan con `ClienteApi`:
- `GET`, `POST`, `PUT`, `DELETE` centralizados.
- `Authorization: Bearer <token>` para endpoints protegidos.
- `Content-Type: application/json` y `Accept: application/json` cuando aplica.
- Maneja respuestas JSON y respuestas vacías.
- Captura `SocketException`, `TimeoutException` y códigos HTTP relevantes.

La aplicación se adapta a las limitaciones del backend:
- la búsqueda de bienes por `codigoBien` se implementa localmente tras obtener `GET /api/elementos`.
- la carga de imágenes usa multipart con campo `Archivo` porque el backend lo requiere.
- no se modifica el contrato de la API; la app respeta los endpoints existentes.

## Tecnologías utilizadas
| Tecnología | Versión / Descripción |
|---|---|
| Flutter | compatible con Dart `^3.11.5` |
| Dart | `3.11.5` |
| Material | Flutter Material UI |
| Provider | `6.1.5+1` |
| http | `1.6.0` |
| flutter_secure_storage | `10.3.1` |
| shared_preferences | `2.5.5` |
| mobile_scanner | `7.4.0` |
| image_picker | `1.2.3` |
| mime | `2.0.0` |
| http_parser | `4.1.2` |
| Android SDK | manejo mediante Gradle y Flutter plugin |
| Gradle | Android Gradle Plugin con Flutter |
| ASP.NET Core | backend consumido en .NET 10 |
| JWT | autenticación y autorización |
| BCrypt | contraseñas en backend |
| Entity Framework Core | persistencia en backend |
| Swagger / OpenAPI | backend documentado |
| Git | control de versiones |
| GitHub | repositorio móvil editable |

## Dependencias Flutter
- `flutter`: SDK base.
- `cupertino_icons`: iconografía iOS/Material.
- `http`: cliente HTTP principal.
- `flutter_secure_storage`: almacenamiento seguro de JWT.
- `shared_preferences`: persistencia local de configuración y estado.
- `mobile_scanner`: lectura de códigos mediante cámara real.
- `image_picker`: selección y captura de fotos.
- `provider`: inyección de dependencias y gestión de estado.
- `mime`: detección del tipo MIME de imágenes.
- `http_parser`: apoyo para multipart y parseo HTTP.
- `flutter_test`: pruebas unitarias y widget.
- `flutter_lints`: reglas de lint para calidad.

## Estructura de carpetas
```text
Proyecto/
├─ android/
│  ├─ app/src/main/AndroidManifest.xml
│  ├─ build.gradle.kts
│  └─ ...
├─ assets/
│  ├─ logo_espe.png
│  └─ .gitkeep
├─ lib/
│  ├─ configuracion/
│  │  └─ configuracion_api.dart
│  ├─ modelos/
│  │  ├─ bien.dart
│  │  ├─ elemento.dart
│  │  ├─ estado_revision_local.dart
│  │  ├─ resultado_api.dart
│  │  ├─ resultado_validacion.dart
│  │  ├─ revision.dart
│  │  ├─ sesion.dart
│  │  └─ usuario.dart
│  ├─ pantallas/
│  │  ├─ pantalla_agregar_bien.dart
│  │  ├─ pantalla_buscar_bien.dart
│  │  ├─ pantalla_configuracion_servidor.dart
│  │  ├─ pantalla_detalle_bien.dart
│  │  ├─ pantalla_escaner.dart
│  │  ├─ pantalla_login.dart
│  │  ├─ pantalla_menu_principal.dart
│  │  ├─ pantalla_registro_usuario.dart
│  │  ├─ pantalla_resumen_revision.dart
│  │  └─ pantalla_revision.dart
│  ├─ servicios/
│  │  ├─ almacenamiento_configuracion.dart
│  │  ├─ almacenamiento_revision.dart
│  │  ├─ almacenamiento_sesion.dart
│  │  ├─ cliente_api.dart
│  │  ├─ servicio_autenticacion_api.dart
│  │  ├─ servicio_elementos_api.dart
│  │  ├─ servicio_imagenes_api.dart
│  │  ├─ servicio_revisiones_api.dart
│  │  └─ servicio_usuarios_api.dart
│  ├─ tema/
│  │  └─ tema_aplicacion.dart
│  ├─ utilidades/
│  │  ├─ constructor_url_imagen.dart
│  │  ├─ sanitizador_entrada.dart
│  │  ├─ validadores_seguridad.dart
│  │  ├─ validador_cedula.dart
│  │  └─ ...
│  ├─ widgets/
│  │  ├─ boton_principal.dart
│  │  ├─ campo_seguro.dart
│  │  └─ visor_imagen_bien.dart
│  └─ main.dart
├─ test/
│  ├─ unit_test.dart
│  └─ widget_test.dart
├─ pubspec.yaml
├─ pubspec.lock
└─ README.md
```

## Explicación de los archivos principales
| Archivo | Responsabilidad | Relación con otros componentes |
|---|---|---|
| `lib/main.dart` | Inicializa configuración, almacenamiento seguro y servicios; define la ruta de inicio según sesión existente. | Arranca la aplicación y registra providers globales. |
| `lib/configuracion/configuracion_api.dart` | Gestiona la URL del servidor con normalización y validación. | Consume `AlmacenamientoConfiguracion` y provee la URL a `ClienteApi`. |
| `lib/servicios/almacenamiento_configuracion.dart` | Guarda la URL del backend en `SharedPreferences`. | Sustenta la configuración dinámica del servidor. |
| `lib/servicios/almacenamiento_sesion.dart` | Guarda el JWT y los datos de sesión en `flutter_secure_storage`. | Protege la sesión y ofrece token para `ClienteApi`. |
| `lib/servicios/almacenamiento_revision.dart` | Guarda el estado local de revisión activa por usuario. | Mantiene persistencia de `EstadoRevisionLocal` tras reinicios de app. |
| `lib/servicios/cliente_api.dart` | Cliente HTTP centralizado que agrega JWT, maneja errores y timeouts. | Usado por todos los servicios de API. |
| `lib/servicios/servicio_autenticacion_api.dart` | Implementa registro e inicio de sesión real con el backend. | Usa `ClienteApi` para `/api/auth/registro` y `/api/auth/login`. |
| `lib/servicios/servicio_elementos_api.dart` | Obtiene catálogo y busca bienes por `codigoBien`. | Realiza filtrado local; es la única forma de consulta de bienes. |
| `lib/servicios/servicio_usuarios_api.dart` | Resuelve responsable por `usuarioId`; implementa caché en memoria. | Mejora rendimiento al mostrar nombres de propietarios. |
| `lib/servicios/servicio_imagenes_api.dart` | Sube fotos usando multipart/form-data al backend. | Devuelve el ID de imagen que luego se usa en `rutaImagen`. |
| `lib/servicios/servicio_revisiones_api.dart` | Controla creación, continuación, escaneo y cierre de revisiones. | Persiste estado localmente y sincroniza con el backend. |
| `lib/modelos/elemento.dart` | Modelo de bienes real con campos `codigoBien`, `nombreBien`, `serie`, `modelo`, `marcaRazaOtros`, `ubicacion`, `rutaImagen`, `usuarioIdPropietario`. | Se mapea directamente contra el backend. |
| `lib/modelos/usuario.dart` | Modelo de usuario con `id`, `cedula`, `nombre`, `email`, `rol`. | Permite resolver responsables y distinguir Admin/User. |
| `lib/modelos/estado_revision_local.dart` | Modelo de revisión local con `usuarioId`, `revisionId`, códigos confirmados y contadores. | Soporta la experiencia de auditoría aunque el backend no provea todos los detalles. |
| `lib/pantallas/pantalla_login.dart` | Login con correo y contraseña, y acceso a configuración del servidor. | Redirige a menú principal o registro. |
| `lib/pantallas/pantalla_registro_usuario.dart` | Registro de usuario real ante el backend. | Utiliza validación de cédula, email y contraseña. |
| `lib/pantallas/pantalla_configuracion_servidor.dart` | Permite ingresar IP/host, puerto y probar `GET /api/health`. | Actualiza la URL activa y guarda en `SharedPreferences`. |
| `lib/pantallas/pantalla_buscar_bien.dart` | Busca bienes por código ingresado. | Usa `ServicioElementosApi` y muestra el detalle con `PantallaDetalleBien`. |
| `lib/pantallas/pantalla_detalle_bien.dart` | Muestra información del bien y responsable. | Descarga la imagen con `VisorImagenBien`. |
| `lib/pantallas/pantalla_revision.dart` | Controla creación/continuación de revisiones, ingreso manual y escaneo. | Usa `ServicioRevisionesApi` y `PantallaEscaner`. |
| `lib/pantallas/pantalla_escaner.dart` | Captura códigos reales con la cámara. | Envía el código detectado al flujo de revisión. |
| `lib/pantallas/pantalla_agregar_bien.dart` | Permite al Admin agregar bienes con foto o galería. | Sube la imagen antes de crear el elemento. |
| `lib/widgets/visor_imagen_bien.dart` | Renderiza imágenes protegidas desde el backend con JWT. | Solicita bytes directamente y maneja errores 401/404. |
| `test/unit_test.dart` | Pruebas unitarias sobre validadores, modelos y cliente HTTP. | Verifica sanitización, regexp y mapeos de respuesta. |
| `test/widget_test.dart` | Prueba de widget que valida la pantalla de login. | Garantiza el arranque inicial de la UI. |

## Configuración dinámica del servidor
La aplicación resuelve la URL del servidor en este orden:
1. URL guardada en `SharedPreferences`.
2. Variable de compilación `--dart-define=API_BASE_URL=http://IP:PUERTO`.
3. Sin URL predeterminada.

Las reglas de validación comprueban:
- protocolo `http://` o `https://`;
- host no vacío;
- puerto entre `1` y `65535`.

La URL final se normaliza quitando barras finales. No se deja hardcodeado `localhost`, `127.0.0.1`, `10.0.2.2` o IP LAN fija en el código.

## Diferencias de conexión según el entorno
| Entorno | Ejemplo de URL | Observación |
|---|---|---|
| Emulador Android con backend en la misma PC | `http://10.0.2.2:5051` | `10.0.2.2` es exclusivo del emulador. No debe persistir como valor almacenado en producción. |
| Teléfono físico con backend en PC local | `http://192.168.X.X:5051` | Usar la IP LAN real de la computadora backend en la misma red. |
| Backend en otra computadora de la red | `http://192.168.Y.Y:5051` | La aplicación debe apuntar a la IP LAN del equipo que corre el servidor. |

## Verificación de conectividad
La app prueba conexión con `GET /api/health` desde la pantalla de servidor.
- Propósito: verificar que el backend está disponible.
- Respuesta esperada: `200 OK` con JSON de estado.
- En caso de timeout o red inalcanzable: muestra mensaje de error.
- Si no hay servidor configurado: obliga a configurar la URL antes de iniciar sesión.

## Autenticación y sesión
El flujo de autenticación es:
1. Registro: `POST /api/auth/registro` con `cedula`, `nombre`, `email`, `password`.
2. Login: `POST /api/auth/login` con `email`, `password`.
3. El backend devuelve un JWT.
4. La aplicación decodifica el JWT y almacena el token en `flutter_secure_storage`.
5. El token se adjunta como `Authorization: Bearer <token>` en solicitudes posteriores.

### Detalles
- El primer usuario registrado se convierte en `Admin` cuando la base de datos está vacía.
- Usuarios siguientes reciben el rol `User` según la lógica del backend.
- La contraseña nunca se almacena en la app.
- El token se usa para acceso a recursos protegidos.
- Si el backend responde `401`, la app cierra sesión y elimina el JWT local.
- Si el backend responde `429`, la app informa bloqueo por exceso de intentos.

### Diagrama de secuencia de login
```mermaid
sequenceDiagram
  usuario->>app: ingresa email y contraseña
  app->>ServicioAutenticacionApi: iniciarSesion()
  ServicioAutenticacionApi->>ClienteApi: POST /api/auth/login
  ClienteApi->>backend: petición HTTP
  backend-->>ClienteApi: JWT
  ClienteApi-->>ServicioAutenticacionApi: token decodificado
  ServicioAutenticacionApi-->>app: sesión iniciada
  app->>FlutterSecureStorage: guarda token seguro
```

## Roles y autorización
| Rol | Funciones permitidas |
|---|---|
| `User` | Consultar bien, iniciar/continuar revisión, configurar servidor, cerrar sesión. |
| `Admin` | Todo lo de `User` más agregar bien. |

### Comentarios
- La aplicación oculta opciones de Admin cuando el rol es `User`.
- La validación de navegación se realiza en la UI.
- El nivel real de autorización lo define el backend; la app no afirma protección que el servidor no implemente.

## Consulta informativa de bienes
Flujo de consulta:
1. El usuario ingresa `codigoBien`.
2. Se hace `trim` y normalización a mayúsculas.
3. Se valida contra lista blanca con regex `^[A-Z0-9-]{3,20}$`.
4. La app obtiene `GET /api/elementos` y filtra localmente por igualdad exacta.
5. Se resuelve el responsable con `usuarioIdPropietario`.
6. Se carga la imagen protegida y se muestra detalle.

### Campos reales mostrados
- `codigoBien`
- `nombreBien`
- `serie`
- `modelo`
- `marcaRazaOtros`
- `ubicacion`
- `rutaImagen`
- `usuarioIdPropietario`

> Nota: la consulta de bienes y el flujo de revisión son operaciones separadas.

## Visualización del responsable
- `usuarioIdPropietario` se recibe del bien.
- La app consulta `GET /api/usuarios/{id}` para resolver el nombre.
- Implementa caché en memoria por ID para evitar consultas repetidas.
- Si no puede resolver el nombre, muestra el GUID parcial en lugar de dejarlo en blanco.

## Gestión de imágenes
### Logo institucional
El asset `assets/logo_espe.png` existe y se usa en la pantalla de login. Si no estuviera disponible, la app muestra un marcador de posición y un texto auxiliar.

### Imágenes de bienes
- La app sube fotos con `POST /api/imagenes`.
- Usa multipart/form-data con el campo exacto `Archivo`.
- Valida tamaño máximo real de 5 MB.
- El backend devuelve un `id` GUID de la imagen.
- La ruta de imagen se construye como `/api/imagenes/{id}`.
- `GET /api/imagenes/{id}` descarga bytes de la imagen con `Authorization: Bearer <token>`.
- Maneja `401`, `404`, error de red y placeholder.
- Preserva proporciones en el visor de imagen.

## Agregar bien
Flujo de Admin:
1. Tomar foto o seleccionar desde galería.
2. Validar tamaño y tipo MIME.
3. Subir la imagen al backend y recibir el ID.
4. Crear el bien con `POST /api/elementos` usando ese ID en `rutaImagen`.
5. El backend asigna al usuario autenticado como propietario.
6. Se muestra confirmación y se regresa al menú.

### Detalles reales
- Campos enviados: `codigoBien`, `nombreBien`, `serie`, `modelo`, `marcaRazaOtros`, `ubicacion`, `rutaImagen`.
- No existe selector de custodio en la app si la API no lo soporta.
- Se evita doble envío mostrando indicadores de carga.
- Errores HTTP se traducen a mensajes amigables.

## Revisión de bienes
- La app busca una revisión `EnCurso` del usuario actual con `GET /api/revisiones`.
- Si existe, continúa la revisión localmente.
- Si no existe, crea una nueva con `POST /api/revisiones`.
- El estado local guarda `usuarioId`, `revisionId`, `codigosConfirmados`, `totalConocido` y fecha.
- El ingreso manual y el escaneo envían el mismo código validado.
- La app persiste el avance localmente y actualiza contadores.

### Diagrama de flujo de revisión
```mermaid
flowchart TD
  A[Usuario inicia revisión] --> B[GET /api/revisiones]
  B --> |Existe EnCurso| C[Recuperar estado local]
  B --> |No existe| D[POST /api/revisiones]
  C --> E[Registro de bienes]
  D --> E
  E --> F[Ingreso manual o cámara]
  F --> G[POST /api/revisiones/{id}/escanear]
  G --> H[Actualizar Set local y contadores]
  H --> I[POST /api/revisiones/{id}/finalizar]
```

## Escaneo real mediante cámara
- Usa el paquete `mobile_scanner`.
- Solicita permiso `CAMERA` en AndroidManifest.
- Detecta códigos y extrae `rawValue`.
- Valida el código usando la misma regla que el ingreso manual.
- Pausa la cámara durante la petición.
- Previene lecturas repetidas con `DetectionSpeed.noDuplicates` y control interno.
- Reanuda la cámara al finalizar la petición.
- Muestra errores de cámara y ofrece ingreso manual.
- Dispone el controlador en `dispose()`.

## Control de duplicados
### Cliente
- Bloqueo de doble toque en botones.
- `Set<String>` local de `codigosConfirmados`.
- Pausa de escaneo mientras se procesa una lectura.
- Contador de códigos únicos revisados.

### Backend
- Respuesta HTTP `409 Conflict` cuando el bien ya fue registrado en la revisión.
- El backend es la autoridad final para la existencia de duplicados.
- El `409` se interpreta como advertencia funcional, no como fallo técnico.

## Contadores
- Total: número de bienes retornados por `GET /api/elementos`.
- Revisados: cantidad de códigos únicos confirmados en la revisión local.
- Pendientes: `max(0, total - revisados)`.

La persistencia local puede desincronizarse si el backend reinicia y pierde datos en memoria.

## Persistencia local de revisión
Se guarda en `SharedPreferences` por `usuarioId`:
- `usuarioId`
- `revisionId`
- `codigosConfirmados`
- `totalConocido`
- `fechaActualizacion`

La app restaura la revisión al reiniciar. Si la revisión deja de existir en el backend, la app limpia el estado local obsoleto.

## Finalización de revisión
- Endpoint: `POST /api/revisiones/{id}/finalizar`.
- Respuesta esperada: `{ id, estado, elementosFaltantes }`.
- Estados: `EnCurso`, `Completada`, `Incompleta`.
- Se requiere confirmación del usuario.
- Evita doble envío de finalización.
- Limpia el estado local una vez finalizada.
- Bloquea nuevos escaneos después de cerrar la revisión.

## Contratos de la API
| Método | Endpoint | Autenticación | Rol | Cuerpo | Respuesta | Uso en Flutter |
|---|---|---|---|---|---|---|
| GET | `/api/health` | no | cualquiera | none | 200 JSON | prueba de configuración del servidor |
| POST | `/api/auth/registro` | no | ninguno | `cedula,nombre,email,password` | 201 JSON | registro de usuario |
| POST | `/api/auth/login` | no | ninguno | `email,password` | 200 JSON `{ token }` | login y almacenamiento JWT |
| GET | `/api/usuarios` | sí | Admin/User | none | lista usuarios | no usado directamente |
| GET | `/api/usuarios/{id}` | sí | Admin/User | none | usuario | resolver responsable |
| GET | `/api/elementos` | sí | Admin/User | none | lista bienes | consulta de inventario |
| GET | `/api/elementos/{id}` | sí | Admin/User | none | elemento | no usado directamente |
| POST | `/api/elementos` | sí | Admin | elemento | 201 creado | agregar bien |
| GET | `/api/revisiones` | sí | Admin/User | none | lista revisiones | detectar revisión en curso |
| GET | `/api/revisiones/{id}` | sí | Admin/User | none | revisión | no usado directamente |
| POST | `/api/revisiones` | sí | Admin/User | none | `{ id }` | iniciar revisión |
| POST | `/api/revisiones/{id}/escanear` | sí | Admin/User | `{ codigoBien }` | 200 | registrar código |
| POST | `/api/revisiones/{id}/finalizar` | sí | Admin/User | none | resultado final | finalizar revisión |
| POST | `/api/imagenes` | sí | Admin/User | multipart `Archivo` | 201 `{ id }` | cargar foto |
| GET | `/api/imagenes/{id}` | sí | Admin/User | none | bytes de imagen | descargar imagen |

## Códigos HTTP manejados
| Código | Significado | Mensaje al usuario |
|---|---|---|
| 200 | Éxito | Operación completada correctamente. |
| 201 | Creado | Recurso creado exitosamente. |
| 400 | Solicitud incorrecta | Datos inválidos o formato incorrecto. |
| 401 | No autorizado | Sesión expirada o credenciales inválidas. |
| 403 | Prohibido | El recurso no está permitido para el rol actual. |
| 404 | No encontrado | Bien o recurso no existe. |
| 409 | Conflicto | El bien ya fue revisado/registrado. |
| 429 | Demasiadas solicitudes | Bloqueo temporal por múltiples intentos. |
| timeout | Límite excedido | El servidor tardó demasiado. Intente de nuevo. |
| pérdida de conexión | Red no disponible | Verifique la red y el servidor. |

## Validación y sanitización
La aplicación utiliza la regex: `^[A-Z0-9-]{3,20}$` para códigos de bien.

Se aplica:
- `trim()` al inicio y final.
- conversión a mayúsculas.
- lista blanca de caracteres permitidos.
- control de longitud entre 3 y 20.
- rechazo de entradas maliciosas como `OR 1=1`, `DROP TABLE`, `script`, saltos de línea, símbolos no permitidos y espacios internos inválidos.

Una entrada rechazada no se transforma silenciosamente en válida.

## Seguridad
- JWT para autenticación.
- `flutter_secure_storage` para guardar el token.
- Bearer token en cada solicitud protegida.
- El backend verifica los claims y el rol.
- Cierre de sesión elimina el JWT.
- No hay contraseñas hardcodeadas en el código móvil.
- No se registra el token en logs.
- La aplicación valida entradas en cliente y el servidor debe validarlas también.
- Se recomienda HTTPS para despliegue productivo.
- El uso de HTTP se restringe a entornos de desarrollo locales.
- No hay conexión directa a bases de datos desde Flutter.
- Se protege contra doble envío y reintentos de formularios.

## Configuración Android
- Permisos declarados: `INTERNET`, `CAMERA`.
- Package ID: `com.example.grupo_movil`.
- `AndroidManifest.xml` contiene la configuración mínima para ejecutar la app y usar la cámara.
- El proyecto está preparado para Android; no hay evidencia de soporte iOS probado.
- El Gradle usa `compileSdkVersion` y `targetSdkVersion` del plugin Flutter.

## Instalación del proyecto
### Requisitos
- Flutter SDK compatible.
- Dart SDK compatible con `^3.11.5`.
- Android SDK.
- Java JDK.
- Android Studio o herramientas de línea de comando.
- Git.

### Comandos
```bash
git clone https://github.com/JDXIX/Proyecto_Grupo_Movil.git
cd Proyecto
flutter pub get
flutter doctor -v
flutter devices
flutter run
```

## Ejecución en emulador
```bash
flutter emulators
flutter emulators --launch Pixel_7_Pro
flutter devices
flutter run -d <ID_DISPOSITIVO>
```
Configurar la URL del backend en la pantalla de servidor antes de iniciar sesión.

## Ejecución en teléfono físico
- Activar opciones de desarrollador.
- Habilitar depuración USB.
- Autorizar el equipo desde el dispositivo.
- Ejecutar `flutter devices`.
- Ejecutar `flutter run -d <ID_DISPOSITIVO>`.
- El dispositivo y el backend deben estar en la misma red local.
- Configurar el backend con la IP LAN del servidor.

> No se afirma prueba física si no existe evidencia en el repositorio.

## Ejecución del backend para integración
El backend se inicia con:
```bash
dotnet run --project SistemaInventario.Api/SistemaInventario.Api.csproj --urls "http://0.0.0.0:5051"
```

Pasos de red:
- obtener la IP LAN con `ipconfig`.
- habilitar el puerto `5051` en el firewall.
- probar `http://<IP_LAN>:5051/api/health` desde el equipo móvil.
- La app no modifica el backend; solo lo consume.

## Pruebas realizadas
El repositorio contiene pruebas automatizadas en `test/unit_test.dart` y `test/widget_test.dart`.
- Validación de códigos y entradas.
- Mapeo de modelos JSON.
- Cliente HTTP simulado para códigos `401`, `403`, `404`, `409` y `429`.
- Prueba de arranque de la pantalla de login.

## Comandos de verificación
```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```
Ruta esperada del APK:
`build/app/outputs/flutter-apk/app-debug.apk`

## Plan de pruebas funcionales
| ID | Escenario | Precondición | Pasos resumidos | Resultado esperado | Estado evidenciado |
|---|---|---|---|---|---|
| FT-01 | Servidor no configurado | App sin URL guardada | Abrir login | Mensaje de configuración requerido | Implementado |
| FT-02 | Health correcto | URL configurada | Probar servidor | `200 /api/health` | Implementado |
| FT-03 | Registro Admin | Backend vacío | Registrar usuario | Cuenta creada y rol Admin | Implementado |
| FT-04 | Registro User | Ya existe un Admin | Registrar usuario | Cuenta creada como User | Implementado |
| FT-05 | Login correcto | Usuario registrado | Ingresar credenciales | Acceso al menú | Implementado |
| FT-06 | Login incorrecto | Usuario existente | Ingresar contraseña errada | Mensaje de credenciales inválidas | Implementado |
| FT-07 | Bloqueo 429 | Múltiples intentos fallidos | Repetir login fallido | Respuesta `429` | Implementado |
| FT-08 | Consulta existente | Bien en inventario | Buscar código | Muestra detalle y responsable | Implementado |
| FT-09 | Consulta inexistente | Bien no registrado | Buscar código | Mensaje `No encontrado` | Implementado |
| FT-10 | Entrada maliciosa | `OR 1=1`, `<script>` | Ingresar código | Rechazo seguro | Implementado |
| FT-11 | Imagen | Admin agrega bien con foto | Subir imagen y crear bien | Imagen disponible | Implementado |
| FT-12 | Revisión | Iniciar auditoría | Registrar códigos | Contadores actualizados | Implementado |
| FT-13 | Duplicado | Código ya escaneado | Escanear mismo código | `409` detectado | Implementado |
| FT-14 | Finalización | Revisión en curso | Finalizar | Resultado con estado | Implementado |
| FT-15 | Admin agrega bien | Usuario Admin | Agregar bien | Bien creado | Implementado |
| FT-16 | User sin acceso a agregar | Usuario User | Entrar al menú | Opción Agregar oculta | Implementado |
| FT-17 | Pérdida de red | Backend inaccesible | Buscar bien / login | Mensaje de conexión | Implementado |
| FT-18 | Token expirado | Token viejo | Hacer petición | Cierre seguro de sesión | Implementado |
| FT-19 | Backend reiniciado | Backend se reinicia | Continuar revisión | Limpieza de estado obsoleto | Implementado |

## Matriz de cumplimiento
| Requerimiento | Implementación | Archivo / componente | Estado |
|---|---|---|---|
| Configuración de servidor | `lib/configuracion/configuracion_api.dart` | Cumplido | |
| GET /api/health | `pantalla_configuracion_servidor.dart` | Cumplido | |
| Registro real | `servicio_autenticacion_api.dart` | Cumplido | |
| Login con JWT | `servicio_autenticacion_api.dart` | Cumplido | |
| Roles Admin/User | `servicio_autenticacion_api.dart` | Cumplido | |
| Consulta de bienes | `servicio_elementos_api.dart` | Cumplido | |
| Responsable real | `servicio_usuarios_api.dart` | Cumplido | |
| Imágenes protegidas | `visor_imagen_bien.dart` | Cumplido | |
| Revisión física | `servicio_revisiones_api.dart` | Cumplido | |
| Escaneo real | `pantalla_escaner.dart` | Cumplido | |
| Control de duplicados | `servicio_revisiones_api.dart` | Cumplido | |
| Persistencia local | `almacenamiento_revision.dart` | Cumplido | |
| Finalización de revisión | `servicio_revisiones_api.dart` | Cumplido | |
| Agregar bien Admin | `pantalla_agregar_bien.dart` | Cumplido | |
| Manejo de errores | `cliente_api.dart` | Cumplido | |
| Dependencia del backend | `README` | Cumplido | |

## Limitaciones reales
- El backend en desarrollo usa base de datos InMemory y puede perder datos al reiniciar.
- No existe búsqueda directa por `codigoBien` en la API; la app filtra localmente `GET /api/elementos`.
- El avance de revisión se guarda localmente y puede desincronizarse si el backend reinicia.
- El propietario se asigna automáticamente al crear un bien; no hay selector de custodio en la app.
- La autorización Admin está limitada por la validación cliente y por el permiso real del backend.
- HTTPS es la recomendación de despliegue; la implementación actual admite HTTP para desarrollo.
- No hay evidencia de prueba en teléfono físico dentro del repositorio.

## Solución de problemas frecuentes
| Problema | Causa probable | Acción recomendada |
|---|---|---|
| Servidor no configurado | No se guardó la URL | Abrir configuración y guardar URL válida |
| `health` no responde | Backend apagado o IP errónea | Verificar `http://IP:5051/api/health` |
| `Connection refused` | Firewall o servidor no escuchando | Abrir puerto 5051 y ejecutar backend |
| Timeout | Red lenta o servidor ocupado | Verificar conectividad y reiniciar server |
| Teléfono fuera de red | No hay misma LAN | Conectar mismo Wi-Fi o usar cable USB |
| 401 | Token expirado | Reingresar sesión |
| 403 | Sin permiso | Revisar rol del usuario |
| 404 | Recurso inexistente | Verificar `codigoBien` o `id` de imagen |
| 409 | Bien duplicado | Confirmar que ya fue registrado |
| 429 | Bloqueo de login | Esperar unos minutos y reintentar |
| Imagen no disponible | Token faltante o 404 | Verificar URL e inicio de sesión |
| Permiso cámara | Cámara no autorizada | Autorizar cámara en Android |
| Emulador sin conexión | Backend no accesible | Usar IP de red local, no `localhost` |
| Revisión obsoleta | Backend reiniciado | Limpiar estado local en la app |
| Backend reiniciado | Base de datos InMemory perdida | Reiniciar revisión y volver a cargar |
| Asset institucional ausente | `assets/logo_espe.png` faltante | Añadir el archivo en `assets/` |

## Evidencias recomendadas para el informe
- Login.
- Configuración del servidor.
- Health exitoso.
- Registro de usuario.
- Menú Admin.
- Menú User.
- Consulta de bien.
- Detalle del bien.
- Fotografía de bien.
- Revisión activa.
- Cámara y escaneo.
- Detección de duplicado.
- Contadores de revisión.
- Resumen final de auditoría.
- Alta de bien.
- `flutter analyze`.
- `flutter test`.
- `flutter build apk --debug`.
- APK generado.
- Backend `GET /api/health`.
- Repositorio backend limpio.

## Relación con Aplicaciones Distribuidas
Este módulo representa el nodo cliente en una arquitectura distribuida.
- El cliente y el servidor se comunican por red.
- La latencia se gestiona con timeouts en `ClienteApi`.
- La app maneja fallos parciales como desconexión y timeout.
- La consistencia final la define el backend.
- El backend es la autoridad para estado de inventario y revisiones.
- La persistencia local permite resiliencia frente a errores de red.
- La separación entre UI, servicios y cliente HTTP reduce el acoplamiento.
- La integración REST facilita escalabilidad y despliegue independiente.

## Flujo completo de extremo a extremo
1. El usuario abre la app.
2. Configura la URL del servidor.
3. La app prueba `GET /api/health`.
4. El usuario se registra o inicia sesión.
5. El backend devuelve un JWT.
6. La app muestra el menú según el rol.
7. El usuario consulta bienes o inicia una revisión.
8. La app hace solicitudes REST al backend.
9. El backend responde con datos reales y/o bytes de imagen.
10. La app actualiza su estado local y muestra resultados.
11. El usuario cierra la sesión.

## Estado actual
- Implementación: el módulo móvil está desarrollado y estructurado para integración real.
- Compilación: no se ha verificado aquí con `flutter build apk --debug` dentro del README, pero la aplicación está preparada para Android.
- Pruebas: existen pruebas unitarias y widget en `test/`.
- APK: la ruta esperada es `build/app/outputs/flutter-apk/app-debug.apk`.
- Emulador: se soporta emulador Android con configuración de backend.
- Backend: no se modifica; es consumido como servicio externo.
- Pendientes físicos: no hay evidencia de ejecución en teléfono físico en el repositorio.

## Conclusiones
El módulo móvil Flutter es un cliente Android real para el backend del Sistema de Inventario y Auditoría de Bienes. La app respeta la división de responsabilidades y se integra mediante REST y JWT. La arquitectura es clara: UI, validación, servicios, cliente HTTP y backend autoritativo.

## Recomendaciones
- Implementar HTTPS en el backend para despliegue productivo.
- Usar un backend persistente en lugar de InMemory en pruebas finales.
- Realizar pruebas físicas en teléfono real.
- Automatizar `flutter analyze`, `flutter test` y `flutter build` en CI.
- Documentar contratos API con Swagger/OpenAPI compartido.
- Mantener los contratos de la API sin cambios arbitrarios.

## Referencias
1. Flutter: https://flutter.dev
2. Dart: https://dart.dev
3. Provider: https://pub.dev/packages/provider
4. http: https://pub.dev/packages/http
5. flutter_secure_storage: https://pub.dev/packages/flutter_secure_storage
6. shared_preferences: https://pub.dev/packages/shared_preferences
7. mobile_scanner: https://pub.dev/packages/mobile_scanner
8. image_picker: https://pub.dev/packages/image_picker
9. mime: https://pub.dev/packages/mime
10. ASP.NET Core: https://learn.microsoft.com/aspnet/core
11. JWT: https://jwt.io
12. Entity Framework Core: https://learn.microsoft.com/ef/core
13. OWASP REST Security: https://owasp.org/www-project-api-security/


