# ServiLink

**Conectando personas con servicios de confianza.**

ServiLink es una aplicación pensada para acercar a las personas que necesitan resolver un problema en su hogar con profesionales independientes que ofrecen esos servicios. La primera etapa contempla especialidades como limpieza, electricidad, plomería y cerrajería.

## El espíritu de la aplicación

Encontrar un profesional confiable puede ser difícil para quien necesita ayuda. Al mismo tiempo, muchos trabajadores independientes dependen de recomendaciones informales para conseguir nuevos clientes. ServiLink busca facilitar ese encuentro en un espacio común, claro y accesible.

La aplicación contempla dos perfiles:

- **Cliente:** busca profesionales, consulta sus perfiles, solicita un servicio y puede compartir su experiencia una vez finalizado el trabajo.
- **Prestador:** presenta su perfil profesional, recibe solicitudes, las acepta o rechaza y gestiona los trabajos realizados.

El propósito es ayudar a ambas partes a encontrarse y coordinar la atención de un servicio con información clara sobre el profesional, la solicitud y su estado.

## Alcance inicial

El producto mínimo viable (MVP) contempla:

- Registro e inicio de sesión para clientes y prestadores.
- Gestión de perfiles personales y profesionales.
- Búsqueda de prestadores por especialidad.
- Consulta del detalle del perfil profesional.
- Creación y seguimiento de solicitudes de servicio.
- Aceptación o rechazo de solicitudes por parte del prestador.
- Finalización del trabajo, historial y calificación del servicio.

El alcance inicial prioriza el flujo principal entre cliente y prestador. La plataforma podrá ampliarse a otras especialidades si el proyecto evoluciona.

## Valores de diseño

- **Confianza:** facilitar que el cliente conozca la experiencia y reputación del profesional.
- **Conexión:** hacer más sencillo el contacto entre quien necesita un servicio y quien puede ofrecerlo.
- **Claridad:** mostrar los datos relevantes y el estado de cada solicitud.
- **Crecimiento:** permitir incorporar nuevas especialidades sin limitar la identidad del producto a un solo oficio.

## Estado del proyecto

ServiLink cuenta con una primera versión MVP desarrollada en Flutter para Android y web. Esta entrega implementa los flujos principales entre clientes y prestadores; sus limitaciones funcionales y los detalles técnicos se describen en el manual técnico.

## Configuración local

La configuración de Supabase se pasa al compilar o ejecutar la app; `.env` no es
un asset y no debe añadirse a `pubspec.yaml`.

1. Copia `servilink/.env.example` a `servilink/.env` y completa las variables.
2. Desde Bash, ejecuta los comandos en la carpeta `servilink`:

```bash
set -a
source .env
set +a
flutter run \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
```

Para generar la web, usa el mismo comando sustituyendo `flutter run` por
`flutter build web`. Los valores incluidos con `--dart-define` forman parte
del cliente compilado y son visibles para sus usuarios. Usa únicamente la
clave pública/publishable de Supabase; nunca incluyas una `service_role` key.

Para los pasos detallados de conexión al backend de evaluación, consulta el
[manual del evaluador](servilink/docs/Manual%20del%20evaluador.md).

## Manual técnico

Consulta el [manual técnico de ServiLink en PDF](servilink/docs/Manual%20t%C3%A9cnico.pdf).

## Mapa de navegación (Penpot)

Prototipo visual de ServiLink que reúne las pantallas de autenticación y los
flujos principales para clientes y prestadores. Permite explorar el registro,
el inicio de sesión, la recuperación de contraseña y las vistas de inicio de
cada perfil.

[Explorar el mapa de navegación interactivo en Penpot](https://design.penpot.app/?screen=viewer&file-id=7d3e61e0-34c6-81f6-8009-064bd3287c0b&page-id=1703bf08-337f-46fc-aa93-f2afd6d28d84&section=interactions&index=4&share-id=e0b72ef6-f533-4657-a206-6f94881f6107)
