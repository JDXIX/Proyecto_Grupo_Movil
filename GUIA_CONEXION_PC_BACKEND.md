# Guía de Conexión de Red Local con el Computador Backend

Esta guía detalla los pasos necesarios para conectar la aplicación móvil de este repositorio con la API de backend ejecutándose en otra computadora de la red local (LAN) durante la prueba presencial.

> [!IMPORTANT]
> **No es necesario modificar el código del backend para que escuche en red local.** Toda la configuración se realiza mediante comandos de ejecución y ajustes de red del sistema operativo.

---

## Instrucciones para el Grupo del Backend

El grupo encargado del backend debe realizar los siguientes pasos en su computadora:

### 1. Conectar a la misma Red Local (LAN)
Asegúrese de que tanto la computadora que ejecuta el backend como el dispositivo móvil (o emulador) que corre la aplicación Flutter estén conectados a la misma red Wi-Fi o red cableada local.

### 2. Obtener la dirección IP LAN
Abra una consola de comandos (Command Prompt o PowerShell) en Windows y ejecute:
```cmd
ipconfig
```
Busque su adaptador de red activo (normalmente "Adaptador de LAN inalámbrica Wi-Fi" o "Adaptador de Ethernet") y anote la **Dirección IPv4** (por ejemplo: `192.168.1.50`).

### 3. Ejecutar la API escuchando en todas las interfaces de red
Por defecto, la API suele configurarse para escuchar solo en `localhost` (`127.0.0.1`), lo que impide conexiones externas. Debe iniciar el servidor vinculándolo a la dirección `0.0.0.0` para que escuche peticiones desde cualquier adaptador de red:

```bash
dotnet run --project SistemaInventario.Api/SistemaInventario.Api.csproj --urls "http://0.0.0.0:5051"
```
*Nota: Si se requiere otro puerto, reemplace `5051` con el puerto deseado.*
**Mantenga la consola abierta** durante todas las pruebas.

### 4. Habilitar el puerto en el Firewall de Windows
Para permitir que la computadora del grupo móvil se comunique con la API, el Firewall del sistema de la computadora backend debe permitir el puerto de entrada:
1. Abra **Firewall de Windows Defender con seguridad avanzada**.
2. Vaya a **Reglas de entrada** (Inbound Rules) y haga clic en **Nueva regla** (New Rule).
3. Seleccione **Puerto** (Port) > **TCP** > Especifique el puerto local: `5051`.
4. Seleccione **Permitir la conexión** (Allow the connection).
5. Aplique para todos los perfiles (Dominio, Privado, Público).
6. Asigne un nombre descriptivo a la regla (ej. `ASP.NET API 5051`) y haga clic en **Finalizar**.

---

## Verificación de la Conexión

### Paso 1: Prueba local (En la PC del backend)
Abra el navegador en la PC del backend y acceda a:
```
http://localhost:5051/api/health
```
Debe responder con un JSON similar a:
```json
{
  "status": "Running",
  "environment": "Development",
  "imagesPath": "wwwroot/images/",
  "timestamp": "2026-07-30T03:39:10Z"
}
```

### Paso 2: Prueba remota (En la PC o Dispositivo del grupo móvil)
Abra el navegador o use un cliente como Postman/Curl en el entorno de desarrollo móvil y acceda a:
```
http://IP_DE_LA_PC_BACKEND:5051/api/health
```
*(Reemplace `IP_DE_LA_PC_BACKEND` por la IP obtenida en la sección anterior, ej. `http://192.168.1.50:5051/api/health`)*.
Si obtiene respuesta, la conexión es correcta y los firewalls están permitiendo el tráfico.

---

## Configuración en la Aplicación Móvil

1. Inicie la aplicación Flutter.
2. En la esquina superior derecha de la pantalla de inicio de sesión, toque el icono de **Ajustes** (o el botón que se despliega si no hay servidor configurado).
3. Ingrese los parámetros de red:
   * **Protocolo**: HTTP (o HTTPS si instalaron certificados ssl en el backend).
   * **Dirección IP o Host**: `192.168.1.50` (la IP de la computadora backend).
   * **Puerto**: `5051`.
4. Pulse en **Probar conexión**.
   * Debe mostrar **"Conexión correcta."**
5. Si la prueba es satisfactoria, presione **Guardar**.
6. A partir de ese momento, la app utilizará esta URL de red local de forma dinámica para realizar la autenticación y consultar inventarios.

---

> [!WARNING]
> **Seguridad de Datos:** No comparta claves de conexión, credenciales de bases de datos, contraseñas de red ni el archivo `appsettings.json` o secretos JWT de producción con terceros ni los suba a repositorios públicos.
