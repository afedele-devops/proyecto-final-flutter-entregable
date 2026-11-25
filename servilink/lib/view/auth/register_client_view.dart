import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/auth/auth_view_model.dart';

class RegisterClientView extends StatefulWidget {
  const RegisterClientView({super.key});

  @override
  State<RegisterClientView> createState() => _RegisterClientViewState();
}

class _RegisterClientViewState extends State<RegisterClientView> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late final AuthViewModel _viewModel;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    _viewModel = getIt<AuthViewModel>();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = await _viewModel.registerClient(
      email: _email.text,
      password: _password.text,
      firstName: _firstName.text,
      lastName: _lastName.text,
      phone: _phone.text,
    );
    if (!mounted) return;
    if (profile != null) context.go(RouteNames.clientHome, extra: profile);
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
              const AuthHeading('Crea tu cuenta'),
              const SizedBox(height: 16),
              AuthField(
                label: 'Nombre',
                hint: '',
                controller: _firstName,
                validator: (value) => validateRequired(value, 'tu nombre'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Apellidos',
                hint: '',
                controller: _lastName,
                validator: (value) => validateRequired(value, 'tus apellidos'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Correo electrónico',
                hint: '',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Teléfono (opcional)',
                hint: '',
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: validatePhone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Contraseña',
                hint: 'Ingresa una contraseña',
                controller: _password,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.next,
                validator: validatePassword,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword ? Icons.visibility_off : Icons.visibility,
                    size: 19,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Confirmar contraseña',
                hint: '',
                controller: _confirmPassword,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                validator: (value) => value != _password.text
                    ? 'Las contraseñas no coinciden.'
                    : validatePassword(value),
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
                label: 'Crear cuenta',
                isLoading: _viewModel.isLoading,
                onPressed: _submit,
              ),
              AuthTextLink(
                label: 'Ya tengo cuenta',
                onPressed: () => context.go(RouteNames.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
