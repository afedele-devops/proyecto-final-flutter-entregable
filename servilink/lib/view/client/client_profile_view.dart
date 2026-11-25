import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_breakpoints.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/client/client_profile_view_model.dart';

class ClientProfileView extends StatefulWidget {
  const ClientProfileView({super.key, this.profile});
  final ProfileModel? profile;

  @override
  State<ClientProfileView> createState() => _ClientProfileViewState();
}

class _ClientProfileViewState extends State<ClientProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  late final ClientProfileViewModel _viewModel =
      getIt<ClientProfileViewModel>();

  @override
  void initState() {
    super.initState();
    _firstName.text = widget.profile?.firstName ?? '';
    _lastName.text = widget.profile?.lastName ?? '';
    _phone.text = widget.profile?.phone ?? '';
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = widget.profile;
    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cargar tu perfil.')),
      );
      return;
    }
    final success = await _viewModel.save(
      id: profile.id,
      firstName: _firstName.text,
      lastName: _lastName.text,
      phone: _phone.text,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Perfil actualizado.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudieron guardar los cambios.',
          ),
        ),
      );
    }
  }

  Future<void> _signOut() async {
    final success = await _viewModel.signOut();
    if (!mounted) return;
    if (success) {
      context.go(RouteNames.login);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudo cerrar la sesión.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Column(
        children: [
          AuthenticatedHeader(profile: widget.profile),
          Expanded(
            child: Form(
              key: _formKey,
              child: ResponsiveBuilder(
                breakpoints: AppBreakpoints.screen,
                xs: (context) => _buildProfileContent(context, wide: false),
                sm: (context) => _buildProfileContent(context, wide: true),
                md: (context) => _buildProfileContent(context, wide: true),
                lg: (context) => _buildProfileContent(context, wide: true),
                xl: (context) => _buildProfileContent(context, wide: true),
                xxl: (context) => _buildProfileContent(context, wide: true),
              ),
            ),
          ),
          ClientBottomNavigationBar(
            profile: widget.profile,
            selectedRoute: RouteNames.clientProfile,
          ),
        ],
      ),
    ),
  );

  Widget _buildProfileContent(BuildContext context, {required bool wide}) {
    final firstNameField = _field('Nombre', _firstName, validator: _required);
    final lastNameField = _field('Apellidos', _lastName, validator: _required);
    final emailField = _field(
      'Correo electrónico',
      null,
      initialValue: widget.profile?.email,
      readOnly: true,
    );
    final phoneField = _field(
      'Teléfono (opcional)',
      _phone,
      keyboardType: TextInputType.phone,
      validator: validatePhone,
    );

    final saveButton = Observer(
      builder: (_) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _viewModel.isSaving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(46),
          ),
          child: _viewModel.isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar cambios'),
        ),
      ),
    );
    final signOutButton = Observer(
      builder: (_) => SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: _viewModel.isSigningOut ? null : _signOut,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: AppColors.brandBlue,
            side: const BorderSide(color: AppColors.inputBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: _viewModel.isSigningOut
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Align(
                  alignment: Alignment.center,
                  child: Text('Cerrar sesión'),
                ),
        ),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          children: [
            const Text(
              'Mi perfil',
              style: TextStyle(
                fontSize: AppTypography.pageTitle,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: firstNameField),
                  const SizedBox(width: 16),
                  Expanded(child: lastNameField),
                ],
              )
            else ...[
              firstNameField,
              lastNameField,
            ],
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: emailField),
                  const SizedBox(width: 16),
                  Expanded(child: phoneField),
                ],
              )
            else ...[
              emailField,
              phoneField,
            ],
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: wide ? 360 : double.infinity,
                child: saveButton,
              ),
            ),
            SizedBox(height: wide ? 40 : 28),
            const Divider(color: AppColors.border),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: wide ? 280 : double.infinity,
                child: signOutButton,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController? controller, {
    String? initialValue,
    String? Function(String?)? validator,
    bool readOnly = false,
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppTypography.label,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          readOnly: readOnly,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(
            fontSize: AppTypography.body,
            color: AppColors.textPrimary,
          ),
          cursorColor: AppColors.brandBlue,
          decoration: InputDecoration(
            hintText: '',
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderStrong),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderStrong),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.brandBlue,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio.'
      : null;
}
