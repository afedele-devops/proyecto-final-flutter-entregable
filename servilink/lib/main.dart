import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    runApp(
      const ServiLinkApp(
        bootstrapMessage:
            'No se pudo cargar .env. Verifica que el archivo exista y esté '
            'declarado como asset en pubspec.yaml.',
      ),
    );
    return;
  }

  final supabaseUrl = dotenv.env['SUPABASE_URL']?.trim() ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';

  final missingConfig = <String>[];
  if (supabaseUrl.isEmpty) missingConfig.add('SUPABASE_URL');
  if (supabaseAnonKey.isEmpty) {
    missingConfig.add('SUPABASE_ANON_KEY');
  }

  if (missingConfig.isNotEmpty) {
    runApp(
      ServiLinkApp(
        bootstrapMessage: 'Falta configurar: ${missingConfig.join(', ')}.',
      ),
    );
    return;
  }

  try {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

    final services = GetIt.instance;
    if (!services.isRegistered<SupabaseClient>()) {
      services.registerLazySingleton<SupabaseClient>(
        () => Supabase.instance.client,
      );
    }

    runApp(const ServiLinkApp());
  } catch (error) {
    runApp(
      ServiLinkApp(bootstrapMessage: 'No se pudo iniciar Supabase: $error'),
    );
  }
}
