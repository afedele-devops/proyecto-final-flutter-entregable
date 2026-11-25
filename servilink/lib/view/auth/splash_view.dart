import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/injection_container.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  static const _minimumSplashDuration = Duration(milliseconds: 900);

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final splashStartedAt = DateTime.now();
    setState(() => _errorMessage = null);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        await _waitForMinimumSplash(splashStartedAt);
        if (!mounted) return;
        _navigate(RouteNames.login);
        return;
      }

      final email = user.email;
      if (email == null || email.isEmpty) {
        await _waitForMinimumSplash(splashStartedAt);
        if (!mounted) return;
        _navigate(RouteNames.login);
        return;
      }

      final profile = await getIt<ProfileRepository>().getById(
        user.id,
        email: email,
      );
      if (!mounted) return;
      await _waitForMinimumSplash(splashStartedAt);
      if (!mounted) return;
      _navigate(
        profile.role == UserRole.client
            ? RouteNames.clientHome
            : RouteNames.providerHome,
        extra: profile,
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage = 'No se pudo restaurar tu sesión. Comprueba tu conexión e intenta de nuevo.',
        );
      }
    }
  }

  Future<void> _waitForMinimumSplash(DateTime startedAt) async {
    final remaining =
        _minimumSplashDuration - DateTime.now().difference(startedAt);
    if (remaining > Duration.zero) await Future<void>.delayed(remaining);
  }

  void _navigate(String location, {Object? extra}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(location, extra: extra);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/servilink-logo.png',
                    width: 340,
                    height: 384,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Conectamos personas con profesionales',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  if (_errorMessage case final message?) ...[
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _restoreSession,
                      child: const Text('Reintentar'),
                    ),
                    TextButton(
                      onPressed: () => context.go(RouteNames.login),
                      child: const Text('Ir al inicio de sesión'),
                    ),
                  ] else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Cargando…',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
