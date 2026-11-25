import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/navigation/app_router.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_theme.dart';
import 'package:servilink/view/shared/bootstrap_error_view.dart';
import 'package:servilink/view/shared/navigation/web_side_navigation.dart';

class ServiLinkApp extends StatefulWidget {
  const ServiLinkApp({
    super.key,
    this.bootstrapMessage,
    this.onRetry,
    this.initialLocation = '/',
    this.initialExtra,
  });

  final String? bootstrapMessage;
  final VoidCallback? onRetry;
  final String initialLocation;
  final Object? initialExtra;

  @override
  State<ServiLinkApp> createState() => _ServiLinkAppState();
}

class _ServiLinkAppState extends State<ServiLinkApp> {
  GoRouter? _router;
  StreamSubscription<Uri>? _deepLinkSubscription;

  @override
  void initState() {
    super.initState();
    if (widget.bootstrapMessage == null) {
      _router = AppRouter.create(
        initialLocation: widget.initialLocation,
        initialExtra: widget.initialExtra,
      );
      if (!kIsWeb) {
        _deepLinkSubscription = AppLinks().uriLinkStream.listen(
          _handleDeepLink,
        );
      }
    }
  }

  @override
  void dispose() {
    _router?.dispose();
    unawaited(_deepLinkSubscription?.cancel());
    super.dispose();
  }

  Future<void> _handleDeepLink(Uri uri) async {
    if (!_hasAuthCallback(uri)) return;
    try {
      await Supabase.instance.client.auth.getSessionFromUrl(uri);
      _router?.go(RouteNames.resetPassword);
    } on AuthException {
      // Invalid or expired recovery links must not enter the reset flow.
    }
  }

  bool _hasAuthCallback(Uri uri) {
    final fragment = Uri.splitQueryString(uri.fragment);
    return uri.queryParameters.containsKey('access_token') ||
        uri.queryParameters.containsKey('code') ||
        fragment.containsKey('access_token') ||
        fragment.containsKey('code');
  }

  @override
  Widget build(BuildContext context) {
    final bootstrapMessage = widget.bootstrapMessage;
    if (bootstrapMessage != null) {
      return MaterialApp(
        title: 'ServiLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: BootstrapErrorView(
          message: bootstrapMessage,
          onRetry: widget.onRetry,
        ),
      );
    }

    return MaterialApp.router(
      title: 'ServiLink',
      onGenerateTitle: (_) => 'ServiLink',
      debugShowCheckedModeBanner: false,
      routerConfig: _router!,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        if (!kIsWeb || child == null) return child ?? const SizedBox.shrink();
        return AnimatedBuilder(
          animation: _router!.routeInformationProvider,
          builder: (context, _) {
            final path = _router!.routeInformationProvider.value.uri.path;
            final isClient = path.startsWith('/client/');
            final isProvider = path.startsWith('/provider/');
            if (!isClient && !isProvider) return child;
            return Row(
              children: [
                WebSideNavigation(
                  path: path,
                  isClient: isClient,
                  onNavigate: (location) => _router!.go(location),
                ),
                Expanded(child: child),
              ],
            );
          },
        );
      },
    );
  }
}
