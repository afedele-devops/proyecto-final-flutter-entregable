# ServiLink

## Configuración local

La configuración de Supabase se pasa al compilar/ejecutar la app; `.env` no es
un asset y no debe añadirse a `pubspec.yaml`.

1. Copia `.env.example` a `.env` y completa las variables.
2. Desde Bash, ejecuta:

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
