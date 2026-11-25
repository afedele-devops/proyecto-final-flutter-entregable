import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:app_links/app_links.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/app.dart';
import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/injection_container.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) runApp(const _StartupSplash());

  final initialDeepLink = kIsWeb ? null : await AppLinks().getInitialLink();
  final baseUri = Uri.base;
  final isPasswordRecovery =
      (kIsWeb &&
          (baseUri.queryParameters['flow'] == 'recovery' ||
              baseUri.queryParameters['type'] == 'recovery' ||
              baseUri.fragment.toLowerCase().contains('type=recovery'))) ||
      (initialDeepLink?.toString().toLowerCase().contains('type=recovery') ??
          false);

  final supabaseUrl = _supabaseUrl.trim();
  final supabaseAnonKey = _supabaseAnonKey.trim();

  final missingConfig = <String>[];
  if (supabaseUrl.isEmpty) missingConfig.add('SUPABASE_URL');
  if (supabaseAnonKey.isEmpty) {
    missingConfig.add('SUPABASE_ANON_KEY');
  }

  if (missingConfig.isNotEmpty) {
    runApp(
      ServiLinkApp(
        bootstrapMessage:
            'Falta configurar ${missingConfig.join(' y ')}. '
            'Pásalas al iniciar o compilar con --dart-define.',
        onRetry: _restart,
      ),
    );
    return;
  }

  try {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
      authOptions: FlutterAuthClientOptions(detectSessionInUri: kIsWeb),
    );
    if (!kIsWeb &&
        initialDeepLink != null &&
        _hasAuthCallback(initialDeepLink)) {
      try {
        await Supabase.instance.client.auth.getSessionFromUrl(initialDeepLink);
      } on AuthException {
        // The recovery screen will report an invalid or expired link.
      }
    }
    // Configure injection container after Supabase initialization
    configureDependencies();

    var initialLocation = kIsWeb ? RouteNames.splash : RouteNames.login;
    Object? initialExtra;
    if (isPasswordRecovery) {
      initialLocation = RouteNames.resetPassword;
    } else if (!kIsWeb) {
      final user = Supabase.instance.client.auth.currentUser;
      final email = user?.email;
      if (user != null && email != null && email.isNotEmpty) {
        try {
          final profile = await getIt<ProfileRepository>().getById(
            user.id,
            email: email,
          );
          initialLocation = profile.role == UserRole.client
              ? RouteNames.clientHome
              : RouteNames.providerHome;
          initialExtra = profile;
        } catch (_) {
          // If the saved profile cannot be restored, let the user sign in again.
        }
      }
    }

    runApp(
      ServiLinkApp(
        initialLocation: initialLocation,
        initialExtra: initialExtra,
      ),
    );
  } catch (error) {
    runApp(
      ServiLinkApp(
        bootstrapMessage: 'No se pudo iniciar Supabase: $error',
        onRetry: _restart,
      ),
    );
  }
}

bool _hasAuthCallback(Uri uri) {
  final fragment = Uri.splitQueryString(uri.fragment);
  return uri.queryParameters.containsKey('access_token') ||
      uri.queryParameters.containsKey('code') ||
      fragment.containsKey('access_token') ||
      fragment.containsKey('code');
}

void _restart() {
  main();
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/servilink-logo.png',
                    width: 300,
                    height: 300,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Conectamos personas con profesionales',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: AppTypography.sectionTitle,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
