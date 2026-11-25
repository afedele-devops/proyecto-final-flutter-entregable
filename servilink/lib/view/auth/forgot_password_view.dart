import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/injection_container.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/auth/auth_view_model.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final AuthViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = getIt<AuthViewModel>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await _viewModel.sendPasswordResetEmail(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: Observer(
        builder: (context) => Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeading(
                'Recupera tu acceso',
                subtitle: 'Te enviaremos instrucciones a tu correo.',
              ),
              const SizedBox(height: 18),
              AuthField(
                label: 'Correo electrónico',
                hint: 'Introduce tu email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value == null || !value.contains('@')
                    ? 'Ingresa un correo válido.'
                    : null,
              ),
              const SizedBox(height: 10),
              AuthFeedback(
                error: _viewModel.errorMessage,
                message: _viewModel.infoMessage,
              ),
              if (_viewModel.errorMessage != null ||
                  _viewModel.infoMessage != null)
                const SizedBox(height: 10),
              AuthPrimaryButton(
                label: 'Enviar instrucciones',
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
}
