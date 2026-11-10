import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/navigation/app_router.dart';
import 'package:servilink/core/theme/app_theme.dart';
import 'package:servilink/view/shared/bootstrap_error_view.dart';

class ServiLinkApp extends StatefulWidget {
  const ServiLinkApp({super.key, this.bootstrapMessage});

  final String? bootstrapMessage;

  @override
  State<ServiLinkApp> createState() => _ServiLinkAppState();
}

class _ServiLinkAppState extends State<ServiLinkApp> {
  GoRouter? _router;

  @override
  void initState() {
    super.initState();
    if (widget.bootstrapMessage == null) {
      _router = AppRouter.create();
    }
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bootstrapMessage = widget.bootstrapMessage;
    if (bootstrapMessage != null) {
      return MaterialApp(
        title: 'ServiLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: BootstrapErrorView(message: bootstrapMessage),
      );
    }

    return MaterialApp.router(
      title: 'ServiLink',
      debugShowCheckedModeBanner: false,
      routerConfig: _router!,
      theme: AppTheme.lightTheme,
    );
  }
}
