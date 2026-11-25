import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/viewmodel/client/client_service_orders_view_model.dart';

class CreateServiceOrderView extends StatefulWidget {
  const CreateServiceOrderView({
    super.key,
    required this.provider,
    this.profile,
  });

  final Map<String, dynamic> provider;
  final ProfileModel? profile;

  @override
  State<CreateServiceOrderView> createState() => _CreateServiceOrderViewState();
}

class _CreateServiceOrderViewState extends State<CreateServiceOrderView> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _address = TextEditingController();
  late final ClientServiceOrdersViewModel _viewModel =
      getIt<ClientServiceOrdersViewModel>();

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  Map<String, dynamic> _relation(String key) {
    final value = widget.provider[key];
    if (value is Map<String, dynamic>) return value;
    if (value is List &&
        value.isNotEmpty &&
        value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return const {};
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = widget.profile;
    final providerId = widget.provider['id'] as String?;
    final specialtyId = widget.provider['specialty_id'] as String?;
    if (profile == null || providerId == null || specialtyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo identificar la cuenta o el profesional.'),
        ),
      );
      return;
    }

    final succeeded = await _viewModel.createRequest(
      clientId: profile.id,
      providerId: providerId,
      specialtyId: specialtyId,
      description: _description.text.trim(),
      address: _address.text.trim(),
    );
    if (!mounted) return;
    if (!succeeded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudo enviar la solicitud.',
          ),
        ),
      );
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solicitud enviada'),
        content: const Text('El profesional recibirá tu solicitud.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
    if (mounted) {
      context.go(RouteNames.clientServiceOrders, extra: profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _relation('users');
    final specialty = _relation('specialties');
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: ClientBottomNavigationBar(
        profile: widget.profile,
        selectedRoute: RouteNames.clientServiceOrders,
      ),
      body: SafeArea(
        child: Column(
          children: [
            AuthenticatedHeader(profile: widget.profile, showBack: true),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                    children: [
                      const Text(
                        'Crear solicitud',
                        style: TextStyle(
                          fontSize: AppTypography.displaySmall,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
                            .trim(),
                        style: const TextStyle(
                          fontSize: AppTypography.titleMedium,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        specialty['name'] as String? ?? 'Profesional',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 22),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Describe el servicio',
                              style: _labelStyle,
                            ),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _description,
                              minLines: 4,
                              maxLines: 6,
                              decoration: _decoration(
                                '¿Qué necesitas resolver?',
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Describe brevemente el trabajo.'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Dirección del servicio',
                              style: _labelStyle,
                            ),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _address,
                              textInputAction: TextInputAction.done,
                              decoration: _decoration('Calle, número y ciudad'),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Ingresa la dirección del servicio.'
                                  : null,
                            ),
                            const SizedBox(height: 24),
                            Observer(
                              builder: (_) => SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: _viewModel.isSubmitting
                                      ? null
                                      : _submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                  child: _viewModel.isSubmitting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Enviar solicitud'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _labelStyle = TextStyle(
  color: AppColors.textSecondary,
  fontSize: AppTypography.bodyCompact,
  fontWeight: FontWeight.w600,
);

InputDecoration _decoration(String hint) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: AppColors.surface,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.inputBorder),
  ),
);
