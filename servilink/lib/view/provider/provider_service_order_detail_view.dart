import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/view/shared/navigation/provider_bottom_navigation_bar.dart';
import 'package:servilink/viewmodel/provider/provider_service_orders_view_model.dart';

class ProviderServiceOrderDetailView extends StatefulWidget {
  const ProviderServiceOrderDetailView({
    super.key,
    required this.request,
    this.profile,
  });
  final Map<String, dynamic> request;
  final ProfileModel? profile;

  @override
  State<ProviderServiceOrderDetailView> createState() =>
      _ProviderServiceOrderDetailViewState();
}

class _ProviderServiceOrderDetailViewState
    extends State<ProviderServiceOrderDetailView> {
  late final ProviderServiceOrdersViewModel _viewModel =
      getIt<ProviderServiceOrdersViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.initializeRequestStatus(
      widget.request['status'] as String? ?? 'PENDING',
    );
  }

  Map<String, dynamic> _map(Object? value) => value is Map<String, dynamic>
      ? value
      : value is List && value.isNotEmpty && value.first is Map<String, dynamic>
      ? value.first as Map<String, dynamic>
      : const {};

  Future<void> _changeStatus(ServiceOrderStatus status) async {
    final success = await _viewModel.changeStatus(
      serviceOrderId: widget.request['id'] as String,
      status: status,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estado actualizado: ${_label(status.databaseValue)}.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudo actualizar la solicitud.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = _map(widget.request['users']);
    final specialty = _map(widget.request['specialties']);
    return Observer(
      builder: (_) {
        final status = _viewModel.currentStatus;
        final pending = status == 'PENDING';
        final accepted = status == 'ACCEPTED';
        final ongoing = status == 'IN_PROGRESS';
        return Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: ProviderBottomNavigationBar(
            profile: widget.profile,
            selected: RouteNames.providerServiceOrders,
          ),
          body: SafeArea(
            child: Column(
              children: [
                AuthenticatedHeader(
                  profile: widget.profile,
                  showBack: true,
                  fallbackInitials: 'AG',
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        children: [
                          const Text(
                            'Detalle de solicitud',
                            style: TextStyle(
                              fontSize: AppTypography.pageTitle,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Chip(
                              label: Text(
                                _label(status),
                                style: const TextStyle(
                                  fontSize: AppTypography.caption,
                                ),
                              ),
                              backgroundColor:
                                  AppColors.pendingStatusBackground,
                              visualDensity: VisualDensity.compact,
                              side: BorderSide.none,
                            ),
                          ),
                          Card(
                            margin: EdgeInsets.zero,
                            color: AppColors.surface,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(13),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cliente: ${client['first_name'] ?? ''} ${client['last_name'] ?? ''}'
                                        .trim(),
                                    style: const TextStyle(
                                      fontSize: AppTypography.label,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Profesional: ${widget.profile?.firstName ?? ''} ${widget.profile?.lastName ?? ''}'
                                        .trim(),
                                    style: const TextStyle(
                                      fontSize: AppTypography.label,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Especialidad: ${specialty['name'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: AppTypography.label,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.request['description'] as String? ?? '',
                            style: const TextStyle(
                              fontSize: AppTypography.body,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Dirección: ${widget.request['address'] ?? ''}',
                            style: const TextStyle(
                              fontSize: AppTypography.label,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Creada: ${_date(widget.request['created_at'] as String?)}',
                            style: const TextStyle(
                              fontSize: AppTypography.caption,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (accepted) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: _viewModel.isSubmitting
                                    ? null
                                    : () => _changeStatus(
                                        ServiceOrderStatus.inProgress,
                                      ),
                                child: const Text('Iniciar trabajo'),
                              ),
                            ),
                          ],
                          if (pending) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: _viewModel.isSubmitting
                                    ? null
                                    : () => _changeStatus(
                                        ServiceOrderStatus.inProgress,
                                      ),
                                child: const Text('Aceptar solicitud'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _viewModel.isSubmitting
                                    ? null
                                    : () => _changeStatus(
                                        ServiceOrderStatus.rejected,
                                      ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  foregroundColor: AppColors.brandBlue,
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text('Rechazar solicitud'),
                                ),
                              ),
                            ),
                          ],
                          if (ongoing) ...[
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 44,
                              child: FilledButton(
                                onPressed: _viewModel.isSubmitting
                                    ? null
                                    : () => _changeStatus(
                                        ServiceOrderStatus.completed,
                                      ),
                                child: const Text('Marcar como completada'),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Al completar el trabajo, el cliente podrá calificar el servicio.',
                                style: TextStyle(
                                  fontSize: AppTypography.label,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                          if (_viewModel.isSubmitting)
                            const Padding(
                              padding: EdgeInsets.only(top: 14),
                              child: Center(child: CircularProgressIndicator()),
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
      },
    );
  }
}

String _label(String value) => switch (value) {
  'PENDING' => 'Pendiente',
  'ACCEPTED' => 'Aceptada',
  'IN_PROGRESS' => 'En curso',
  'COMPLETED' => 'Completada',
  'REJECTED' => 'Rechazada',
  'CANCELLED' => 'Cancelada',
  _ => value,
};

String _date(String? value) {
  if (value == null) return '—';
  final date = DateTime.tryParse(value)?.toLocal();
  if (date == null) return value;
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
