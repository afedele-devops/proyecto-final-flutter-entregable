import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final missingConfig = <String>[];
  if (_supabaseUrl.isEmpty) missingConfig.add('SUPABASE_URL');
  if (_supabaseAnonKey.isEmpty) missingConfig.add('SUPABASE_ANON_KEY');

  if (missingConfig.isNotEmpty) {
    runApp(
      ServiLinkApp(
        bootstrapMessage: 'Falta configurar: ${missingConfig.join(', ')}.',
      ),
    );
    return;
  }

  try {
    await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);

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
