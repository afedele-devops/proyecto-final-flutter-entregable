import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/auth/auth_view_model.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  late final AuthViewModel _viewModel = getIt<AuthViewModel>();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final updated = await _viewModel.updatePassword(_passwordController.text);
    if (!mounted || !updated) return;
    context.go(RouteNames.login);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contraseña actualizada. Inicia sesión.')),
    );
  }

  @override
  Widget build(BuildContext context) => AuthPage(
    child: Observer(
      builder: (_) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthHeading(
              'Crea una nueva contraseña',
              subtitle: 'Usa al menos 8 caracteres para proteger tu cuenta.',
            ),
            const SizedBox(height: 18),
            AuthField(
              label: 'Nueva contraseña',
              controller: _passwordController,
              obscureText: true,
              validator: validatePassword,
            ),
            const SizedBox(height: 12),
            AuthField(
              label: 'Confirmar contraseña',
              controller: _confirmController,
              obscureText: true,
              validator: (value) => value != _passwordController.text
                  ? 'Las contraseñas no coinciden.'
                  : null,
            ),
            if (_viewModel.errorMessage != null) ...[
              const SizedBox(height: 10),
              AuthFeedback(error: _viewModel.errorMessage),
            ],
            const SizedBox(height: 14),
            AuthPrimaryButton(
              label: 'Actualizar contraseña',
              isLoading: _viewModel.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            AuthTextLink(
              label: 'Volver a iniciar sesión',
              onPressed: () => context.go(RouteNames.login),
            ),
          ],
        ),
      ),
    ),
  );
}
