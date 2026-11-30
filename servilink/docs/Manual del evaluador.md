# Manual del evaluador

## Conexión con el backend de evaluación

La aplicación local se conecta a la instancia Supabase desplegada para ServiLink.
Antes de configurar la app, el evaluador debe solicitar al equipo la URL del
proyecto y la clave pública `anon`/publishable por un canal distinto al
repositorio. Estos valores no se incluyen ni deben subirse al repositorio.
No se necesita crear otro proyecto ni aplicar las migraciones.

La clave pública permite inicializar el cliente de Supabase; el acceso a los
datos sigue sujeto a las políticas Row Level Security (RLS) del backend.
**Nunca se debe usar ni compartir una clave `service_role` en la aplicación.**

## Requisitos y comprobación del entorno

- Instala una versión de Flutter compatible con el SDK de Dart indicado en
  `pubspec.yaml` (actualmente `^3.13.4`).
- Para ejecutar en Android, instala Android SDK, acepta sus licencias y conecta
  un dispositivo o inicia un emulador. Si `flutter doctor` indica que faltan
  licencias, acepta los términos con:

  ```bash
  flutter doctor --android-licenses
  ```
- Para ejecutar y probar la versión web en el navegador, instala Google Chrome.
  Chrome no es necesario para generar los archivos con `flutter build web`.

Desde la carpeta `servilink`, comprueba la instalación y los dispositivos
disponibles:

```bash
flutter --version
flutter doctor
flutter devices
```

`flutter doctor` informa de herramientas o licencias que falten. Antes de
ejecutar la app, confirma que `flutter devices` muestre el dispositivo Android
o el destino Chrome que quieres usar. Si hay varios destinos, selecciónalo con
`flutter run -d <id-del-dispositivo>` y agrega los argumentos `--dart-define`
de la configuración correspondiente. En Windows PowerShell se puede usar el
mismo comando `flutter devices`; para ejecutar, conserva la sintaxis PowerShell
mostrada en la configuración.

## Configuración local

1. Clona o descarga el repositorio si aún no lo hiciste.
2. Desde una terminal, entra a la carpeta de la aplicación:

   ```bash
   cd servilink
   ```

3. Crea el archivo local a partir de la plantilla y completa
   `SUPABASE_URL` y `SUPABASE_ANON_KEY` con los valores solicitados al equipo
   por el otro canal.

   **macOS (Terminal con zsh o Bash):**

   ```bash
   cp .env.example .env
   nano .env
   ```

   **Windows (PowerShell):**

   ```powershell
   Copy-Item .env.example .env
   notepad .env
   ```

   El contenido de `.env` debe tener este formato, reemplazando los valores de
   ejemplo:

   ```dotenv
   SUPABASE_URL=https://<id-del-proyecto>.supabase.co
   SUPABASE_ANON_KEY=<clave-publica-anon-o-publishable>
   ```

   No añadas comillas ni compartas o subas el archivo `.env`. Está excluido del
   repositorio; `.env.example` contiene solo valores ilustrativos.

4. Desde la misma terminal que usarás para ejecutar Flutter, carga las
   variables e inicia la aplicación.

   **macOS (Terminal con zsh o Bash):**

   ```bash
   set -a
   source .env
   set +a
   flutter pub get
   flutter run \
     --dart-define="SUPABASE_URL=$SUPABASE_URL" \
     --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
   ```

   **Windows (PowerShell):** define las variables en la sesión actual usando
   los mismos valores que guardaste en `.env`, y ejecuta:

   ```powershell
   $env:SUPABASE_URL = "https://<id-del-proyecto>.supabase.co"
   $env:SUPABASE_ANON_KEY = "<clave-publica-anon-o-publishable>"
   flutter pub get
   flutter run `
     "--dart-define=SUPABASE_URL=$env:SUPABASE_URL" `
     "--dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
   ```

   Para ejecutar la versión web en Chrome en macOS:

   ```bash
   flutter run -d chrome \
     --dart-define="SUPABASE_URL=$SUPABASE_URL" \
     --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
   ```

   En PowerShell:

   ```powershell
   flutter run -d chrome `
     "--dart-define=SUPABASE_URL=$env:SUPABASE_URL" `
     "--dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
   ```

   Para generar los archivos web en macOS:

   ```bash
   flutter build web \
     --dart-define="SUPABASE_URL=$SUPABASE_URL" \
     --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
   ```

   En PowerShell:

   ```powershell
   flutter build web `
     "--dart-define=SUPABASE_URL=$env:SUPABASE_URL" `
     "--dart-define=SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
   ```

Flutter no lee `.env` automáticamente. En macOS, vuelve a cargar las variables
con `source .env` en cada terminal nueva. En PowerShell, define de nuevo las
variables `$env:SUPABASE_URL` y `$env:SUPABASE_ANON_KEY` en cada sesión. Los
valores pasados mediante `--dart-define` se incorporan al cliente compilado y
pueden ser visibles para sus usuarios; por eso solo se utiliza la clave pública
y el control de acceso se realiza mediante RLS.

## Cuentas y pruebas

- El evaluador puede crear sus propias cuentas de Cliente y Prestador desde la
  aplicación. Actualmente, el registro no requiere verificar el correo.
- Para probar la recuperación de contraseña se requiere acceso al correo usado,
  porque el flujo envía allí el enlace de recuperación.
- La app apunta al backend desplegado compartido. Las cuentas y los datos que
  cree el evaluador se guardarán en esa instancia y estarán sujetos a sus
  políticas RLS. Se recomienda usar correos y datos de prueba, no información
  personal real.

## Solución de problemas

- Si la aplicación indica que falta configuración, comprueba que `.env` tenga
  ambos valores y que hayas ejecutado los comandos en la misma terminal.
- Si no logra conectar, verifica la URL y la clave pública recibidas, además de
  la conexión a Internet.
- Si una operación devuelve un error de permisos, puede estar bloqueada por las
  políticas RLS; la clave pública no omite esas políticas.
