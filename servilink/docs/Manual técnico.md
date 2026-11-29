# Manual técnico - ServiLink

> **Estado:** versión definitiva.

## 1. Datos generales

| Elemento | Descripción |
|---|---|
| Proyecto | ServiLink |
| Versión de referencia | 0.1.0 (`pubspec.yaml`: `0.1.0+1`) |
| Tipo de aplicación | Aplicación multiplataforma Flutter con cliente Android y web |
| Propósito | Conectar a personas que necesitan servicios para el hogar con profesionales que los ofrecen |
| Backend | Supabase Auth y base de datos PostgreSQL expuesta mediante la API de Supabase |

## 2. Finalidad y alcance

ServiLink facilita el contacto entre **clientes** y **profesionales** de
servicios para el hogar. Los clientes pueden explorar profesionales por
especialidad, crear y consultar solicitudes de servicio y calificar órdenes de
servicio completadas. Los profesionales pueden administrar su perfil y consultar
y actualizar el estado de las solicitudes que reciben.

La aplicación contempla dos roles:

- **Cliente:** crea solicitudes dirigidas a profesionales y consulta su
  historial.
- **Profesional:** registra su especialidad, descripción y experiencia, y
  gestiona las órdenes de servicio recibidas.

El alcance de esta versión se centra en perfiles, especialidades, órdenes de
servicio y calificaciones. La autenticación y los datos persistentes dependen
de un proyecto Supabase configurado.

## 3. Herramientas y tecnologías

| Herramienta o tecnología | Uso |
|---|---|
| Flutter 3.47.5 | Framework de interfaz y compilación multiplataforma |
| Dart 3.13.4 | Lenguaje de programación |
| Android SDK | Compilación y ejecución en dispositivos Android |
| Gradle y Kotlin/JVM 17 | Configuración y compilación de Android |
| Supabase Auth | Registro, inicio y cierre de sesión y recuperación de contraseña |
| Supabase PostgreSQL / PostgREST | Persistencia y acceso a los datos del proyecto |
| MobX y `flutter_mobx` | Estado reactivo de la interfaz |
| `go_router` | Navegación y definición de rutas |
| `get_it` | Inyección de dependencias |
| `flutter_screenutil_plus` | Adaptación de la interfaz a distintos anchos |
| `google_fonts` | Tipografía Poppins |
| Flutter Test | Pruebas automatizadas de widgets y lógica |
| GitHub Actions | Integración continua: análisis estático y pruebas |

Las versiones de paquetes se administran en `pubspec.yaml` y
`pubspec.lock`. La versión del IDE usado para desarrollar no está fijada en el
repositorio.

## 4. Arquitectura y organización del código

La aplicación sigue **MVVM (Model–View–ViewModel)** y separa las
responsabilidades de interfaz, estado y acceso a datos.

```text
Vista (lib/view)
      │ eventos / observación del estado
      ▼
ViewModel MobX (lib/viewmodel)
      │ operaciones de dominio
      ▼
Contrato Repository (lib/core/repository)
      │ implementación Supabase
      ▼
Supabase Auth / PostgreSQL

Modelos y enumeraciones compartidos: lib/core/model y lib/core/constants
Rutas: lib/core/navigation
Tema y breakpoints: lib/core/theme
Registro de dependencias: lib/injection_container.dart (GetIt)
```

### Responsabilidades por capa

- **View (`lib/view/`):** muestra pantallas y componentes; observa los estados
  de los ViewModels y envía acciones del usuario.
- **ViewModel (`lib/viewmodel/`):** mantiene estado observable, ejecuta
  operaciones asíncronas y prepara datos para las vistas. MobX usa
  `@observable`, `@computed` y `@action`; los archivos `.g.dart` son código
  generado.
- **Repository (`lib/core/repository/`):** define contratos y encapsula las
  consultas y mutaciones de Supabase. Las vistas no acceden directamente a las
  tablas.
- **Model (`lib/core/model/`):** representa perfiles, profesionales,
  especialidades, órdenes de servicio y calificaciones, incluyendo conversión
  JSON.
- **Inyección (`lib/injection_container.dart`):** registra implementaciones
  de repositorios como singletons diferidos y ViewModels como factories.
- **Navegación (`lib/core/navigation/`):** `GoRouter` reúne las rutas de
  autenticación, cliente y profesional.

### Patrones aplicados

- **MVVM:** separación de vistas, estado y acceso a datos.
- **Repository Pattern:** contratos e implementaciones intercambiables para
  las fuentes de datos.
- **Dependency Injection:** registro y resolución de dependencias mediante
  GetIt.
- **Singleton:** los repositorios se registran como singletons diferidos;
  los ViewModels se crean mediante factories.

## 5. Navegación y flujos principales

### Autenticación

1. La persona abre el inicio de sesión o elige uno de los tipos de registro.
2. El formulario valida los datos en el cliente.
3. Supabase Auth administra la identidad y la sesión.
4. Un trigger de base de datos crea el perfil público asociado al usuario; para
   un profesional también crea su registro profesional.
5. Al iniciar sesión, el perfil determina la pantalla inicial del rol.
6. La recuperación utiliza Supabase Auth y un enlace de retorno. En Android se
   configura el esquema `servilink://reset-password`; en web se usa el flujo de
   recuperación de la aplicación.

### Flujo de cliente

1. Explorar profesionales y especialidades.
2. Consultar el detalle y reseñas del profesional.
3. Crear una orden de servicio con descripción y dirección.
4. Consultar órdenes de servicio activas e historial y su estado.
5. Calificar una orden de servicio completada.

### Flujo de profesional

1. Completar perfil, especialidad, descripción y años de experiencia.
2. Consultar solicitudes recibidas.
3. Actualizar el estado de una orden de servicio según las transiciones permitidas.
4. Consultar historial, perfil y calificaciones.

### Ciclo de estados de una orden de servicio

La base de datos limita los cambios a estas transiciones:

```text
PENDING ──► ACCEPTED ──► IN_PROGRESS ──► COMPLETED
   │             │
   ├──► REJECTED └──► CANCELLED
   └──► CANCELLED
```

Los detalles de una orden de servicio —cliente, profesional, especialidad,
descripción, dirección y fecha de creación— quedan inmutables después de
crearla.

## 6. Interfaz y adaptación responsive

El tema central se define en `lib/core/theme/app_theme.dart` y la paleta de
marca en `lib/core/theme/app_colors.dart`. El tema actual usa **Poppins** y una
paleta azul y naranja basada en la identidad visual de ServiLink.

Los breakpoints compartidos se definen en
`lib/core/theme/app_breakpoints.dart`:

| Categoría | Ancho lógico |
|---|---:|
| Móvil | `≤600 px` |
| Tablet | `>600–1024 px` |
| Escritorio | `>1024–1366 px` |
| Pantalla grande | `>1366 px` |

La interfaz reorganiza navegación y contenido según el espacio disponible. En
las pantallas de autenticación y formularios largos, el contenido conserva el
desplazamiento vertical cuando la altura es reducida.

### Evidencia visual en tablet

Las siguientes capturas comparan la adaptación de las vistas en orientación
vertical y apaisada en una tablet Android. Las rutas son relativas a este
archivo.

### Autenticación y recuperación de acceso

#### Inicio de sesión

![Inicio de sesión — vertical](../evidencias/responsive/tablet/usuario/inicio-sesion-vertical.png){ width=38% }
![Inicio de sesión — apaisado](../evidencias/responsive/tablet/usuario/inicio-sesion-apaisado.png){ width=38% }

#### Recuperación de acceso

![Recuperación — vertical](../evidencias/responsive/tablet/usuario/recuperacion-vertical.png){ width=38% }
![Recuperación — apaisado](../evidencias/responsive/tablet/usuario/recuperacion-apaisado.png){ width=38% }

#### Validación del correo

![Validación de recuperación — vertical](../evidencias/responsive/tablet/usuario/recuperacion-validacion-vertical.png){ width=38% }
![Validación de recuperación — apaisado](../evidencias/responsive/tablet/usuario/recuperacion-validacion-apaisado.png){ width=38% }

### Vistas del cliente en distintas orientaciones

#### Inicio

![Inicio del cliente — vertical](../evidencias/responsive/tablet/cliente/servilink-tablet-client-home-vertical.png){ width=38% }
![Inicio del cliente — apaisado](../evidencias/responsive/tablet/cliente/servilink-tablet-client-home-apaisado.png){ width=38% }

#### Solicitudes

![Solicitudes del cliente — vertical](../evidencias/responsive/tablet/cliente/servilink-tablet-client-orders-history-vertical.png){ width=38% }
![Solicitudes del cliente — apaisado](../evidencias/responsive/tablet/cliente/servilink-tablet-client-orders-history-apaisado.png){ width=38% }

### Vistas del proveedor en distintas orientaciones

#### Historial

![Historial del proveedor — vertical](../evidencias/responsive/tablet/proveedor/servilink-tablet-provider-history-vertical.png){ width=38% }
![Historial del proveedor — apaisado](../evidencias/responsive/tablet/proveedor/servilink-tablet-provider-history-apaisado.png){ width=38% }

#### Reseñas

![Reseñas del proveedor — vertical](../evidencias/responsive/tablet/proveedor/servilink-tablet-provider-reviews-vertical.png){ width=38% }
![Reseñas del proveedor — apaisado](../evidencias/responsive/tablet/proveedor/servilink-tablet-provider-reviews-apaisado.png){ width=38% }

### Otras evidencias responsive

Para mayor referencia el repositorio conserva, además de las incluidas en este documento, el total de capturas
responsive:

- `evidencias/responsive/tablet/usuario/`: inicio de sesión, recuperación,
  validación del correo y registros de cliente y proveedor en orientación
  vertical y apaisada.
- `evidencias/responsive/tablet/cliente/`: vistas Inicio, Buscar, Solicitudes
  y Perfil en ambas orientaciones.
- `evidencias/responsive/tablet/proveedor/`: vistas Inicio, Solicitudes,
  Historial, Perfil y Reseñas en ambas orientaciones.

## 7. Persistencia y modelo de datos

La persistencia utiliza **Supabase PostgreSQL**. Las migraciones de esquema y
políticas se encuentran en `supabase/migrations/`. La aplicación accede a los
datos con el SDK de Supabase, que utiliza la API REST/PostgREST.

### Entidades principales

| Tabla | Propósito | Campos principales |
|---|---|---|
| `auth.users` | Identidad y autenticación administradas por Supabase Auth | `id`, correo y credenciales gestionadas por Auth |
| `public.users` | Perfil básico y rol de cada cuenta | `id`, `first_name`, `last_name`, `phone`, `role`, `created_at` |
| `public.specialties` | Catálogo de especialidades | `id`, `name`, `description` |
| `public.providers` | Información profesional adicional | `id`, `user_id`, `specialty_id`, `description`, `experience_years` |
| `public.service_orders` | Solicitudes de servicio y su ciclo de vida | `id`, `client_id`, `provider_id`, `specialty_id`, `description`, `address`, `status`, `created_at` |
| `public.ratings` | Calificación asociada a una orden de servicio | `id`, `service_order_id`, `client_id`, `provider_id`, `score`, `comment`, `created_at`, `updated_at` |

El correo pertenece a `auth.users`; no se duplica en `public.users`. El UUID
del perfil público comparte el identificador de su usuario de Auth.

### Diagrama entidad-relación

```mermaid
erDiagram
    direction LR
    AUTH_USERS ||--|| USERS : "identidad"
    USERS ||--o| PROVIDERS : "perfil profesional"
    SPECIALTIES ||--o{ PROVIDERS : "clasifica"
    USERS ||--o{ SERVICE_ORDERS : "cliente"
    PROVIDERS ||--o{ SERVICE_ORDERS : "atiende"
    SPECIALTIES ||--o{ SERVICE_ORDERS : "define"
    SERVICE_ORDERS ||--o| RATINGS : "recibe"
    USERS ||--o{ RATINGS : "cliente califica"
    PROVIDERS ||--o{ RATINGS : "profesional recibe"

    AUTH_USERS {
        uuid id PK
        text email
    }
    USERS {
        uuid id PK, FK
        text first_name
        text last_name
        text phone
        text role
        timestamptz created_at
    }
    SPECIALTIES {
        uuid id PK
        text name
        text description
    }
    PROVIDERS {
        uuid id PK
        uuid user_id FK
        uuid specialty_id FK
        text description
        integer experience_years
    }
    SERVICE_ORDERS {
        uuid id PK
        uuid client_id FK
        uuid provider_id FK
        uuid specialty_id FK
        text description
        text address
        text status
        timestamptz created_at
    }
    RATINGS {
        uuid id PK
        uuid service_order_id FK
        uuid client_id FK
        uuid provider_id FK
        integer score
        text comment
        timestamptz created_at
        timestamptz updated_at
    }
```

`service_order_id` es único en `ratings`, por lo que una orden de servicio admite como
máximo una calificación. El puntaje está restringido a valores entre 1 y 5.
La especialidad se asocia tanto al perfil profesional como a la orden de servicio.

### Operaciones implementadas

- **Crear:** registro de órdenes de servicio, creación de perfiles mediante triggers y
  envío/actualización de calificaciones.
- **Consultar:** perfiles, especialidades, profesionales, órdenes de servicio e
  historial/reseñas.
- **Actualizar:** perfiles, estado de órdenes de servicio y calificación de una
  orden de servicio.
- **Eliminar:** no se ofrece una operación de eliminación desde los
  repositorios actuales; la base de datos aplica eliminación en cascada en
  relaciones específicas, como perfil de Auth a perfil público y orden de servicio a
  calificación.

Por lo tanto, las operaciones de la aplicación cubren creación, consulta y
actualización. La eliminación funcional desde la interfaz no está implementada
en este MVP y se tendrá en cuenta para futuras versiones.

## 8. Seguridad y configuración

- Row Level Security (RLS) está habilitado en las tablas públicas principales.
- Las políticas limitan el acceso según la identidad autenticada y el rol o la
  participación en la orden de servicio.
- Las funciones y triggers de la base de datos crean perfiles y protegen
  invariantes como la inmutabilidad del rol y las transiciones de estado.
- La app recibe la URL y la clave pública de Supabase como `--dart-define`.
  Estas variables forman parte del cliente compilado; nunca debe incluirse una
  clave `service_role`.
- `.env.example` contiene valores de ejemplo. `.env` local no se versiona.

Para ejecutar localmente, copia `.env.example` a `.env`, completa las variables
del proyecto Supabase y pásalas a Flutter mediante `--dart-define`, como se
describe en el README.

## 9. Pruebas y calidad

El repositorio incluye pruebas en `test/`. Entre ellas hay pruebas de widgets
del circuito de autenticación en viewports de móvil vertical y apaisado, tablet,
escritorio y pantalla grande, además de pruebas de flujos y componentes del
proyecto.

La integración continua de `.github/workflows/ci.yaml` se ejecuta en `push` y
`pull_request` y realiza:

```bash
flutter analyze
flutter test
```

En la última validación local del proyecto ambos comandos finalizaron sin
errores y las 18 pruebas reportaron éxito. Este dato debe actualizarse si se
modifica o amplía la suite antes de la entrega.

## 10. Ejecución y compilación

Requisitos: Flutter/Dart compatibles con las versiones del proyecto, Android
SDK para ejecutar o compilar Android y credenciales de un proyecto Supabase.

Comandos locales de referencia:

```bash
flutter pub get
flutter analyze
flutter test
flutter run \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
```

La configuración inicial de variables se explica en el README. No se incluyen
credenciales reales en este manual.

## 11. Estado de entrega y limitaciones

### Pendiente para la entrega

- Confirmar con el equipo evaluador la política de publicación, el acceso al
  repositorio y si se requiere publicar la aplicación en Google Play.
- Confirmar si la rúbrica exige dos familias tipográficas; el tema actual
  mantiene Poppins.

### Limitación funcional conocida

- La eliminación de registros desde la interfaz no está implementada en este
  MVP; se tendrá en cuenta para las siguientes versiones.

## 12. Referencias dentro del repositorio

- Código de la aplicación: `lib/`
- Migraciones, triggers y políticas de datos: `supabase/migrations/`
- Configuración y dependencias Flutter: `pubspec.yaml`
- Pruebas: `test/`
- Integración continua: `.github/workflows/ci.yaml`
- Instrucciones de configuración local: `README.md`
- Evidencias responsive de tablet: `evidencias/responsive/tablet/`, con
  capturas verticales y apaisadas de autenticación, navegación del cliente y
  vistas del profesional.
