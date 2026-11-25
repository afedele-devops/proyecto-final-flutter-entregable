import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/provider_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/viewmodel/provider/provider_service_orders_view_model.dart';

class ProviderServiceOrdersView extends StatefulWidget {
  const ProviderServiceOrdersView({
    super.key,
    this.profile,
    this.initialStatus = 'PENDING',
  });
  final ProfileModel? profile;
  final String initialStatus;

  @override
  State<ProviderServiceOrdersView> createState() =>
      _ProviderServiceOrdersViewState();
}

class _ProviderServiceOrdersViewState extends State<ProviderServiceOrdersView> {
  late final ProviderServiceOrdersViewModel _viewModel =
      getIt<ProviderServiceOrdersViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.loadProviderOrders(
      widget.profile?.id,
      status: widget.initialStatus,
    );
  }

  void _setFilter(String? value) {
    if (value == null) return;
    _viewModel.loadProviderOrders(widget.profile?.id, status: value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Column(
        children: [
          AuthenticatedHeader(profile: widget.profile, fallbackInitials: 'AG'),
          Expanded(
            child: Observer(
              builder: (context) {
                if (_viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_viewModel.errorMessage != null) {
                  return _Message(
                    text: _viewModel.errorMessage!,
                    onRetry: () =>
                        _viewModel.loadProviderOrders(widget.profile?.id),
                  );
                }
                final rows = _viewModel.orders;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        const Text(
                          'Solicitudes recibidas',
                          style: TextStyle(
                            fontSize: AppTypography.pageTitle,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Estado',
                          style: TextStyle(
                            fontSize: AppTypography.label,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _viewModel.statusFilter,
                          style: const TextStyle(
                            fontSize: AppTypography.body,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.brandBlue,
                                width: 1.5,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'PENDING',
                              child: Text('Pendientes'),
                            ),
                            DropdownMenuItem(
                              value: 'ACCEPTED',
                              child: Text('Aceptadas'),
                            ),
                            DropdownMenuItem(
                              value: 'IN_PROGRESS',
                              child: Text('En curso'),
                            ),
                          ],
                          onChanged: _setFilter,
                        ),
                        const SizedBox(height: 10),
                        if (rows.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 20),
                            child: Text(
                              'No hay solicitudes en este estado.',
                              style: TextStyle(
                                fontSize: AppTypography.label,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          ...rows.map(
                            (row) =>
                                _RequestCard(row: row, profile: widget.profile),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          ProviderBottomNavigationBar(
            profile: widget.profile,
            selected: RouteNames.providerServiceOrders,
          ),
        ],
      ),
    ),
  );
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.row, required this.profile});
  final Map<String, dynamic> row;
  final ProfileModel? profile;

  Map<String, dynamic> _map(Object? value) => value is Map<String, dynamic>
      ? value
      : value is List && value.isNotEmpty && value.first is Map<String, dynamic>
      ? value.first as Map<String, dynamic>
      : const {};

  @override
  Widget build(BuildContext context) {
    final client = _map(row['users']);
    final specialty = _map(row['specialties']);
    return Card(
      margin: const EdgeInsets.only(top: 10),
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => context.push(
          RouteNames.providerServiceOrderDetail,
          extra: {'request': row, 'profile': profile},
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusPill(text: _status(row['status'] as String? ?? '')),
              const SizedBox(height: 6),
              Text(
                '${client['first_name'] ?? ''} ${client['last_name'] ?? ''} · ${specialty['name'] ?? ''}',
                style: const TextStyle(
                  fontSize: AppTypography.label,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                row['description'] as String? ?? '',
                style: const TextStyle(
                  fontSize: AppTypography.bodyCompact,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                row['address'] as String? ?? '',
                style: const TextStyle(
                  fontSize: AppTypography.label,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Ver detalle',
                  style: TextStyle(
                    fontSize: AppTypography.caption,
                    color: AppColors.brandBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Chip(
    label: Text(text, style: const TextStyle(fontSize: AppTypography.caption)),
    backgroundColor: AppColors.pendingStatusBackground,
    visualDensity: VisualDensity.compact,
    side: BorderSide.none,
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.onRetry});
  final String text;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text),
        const SizedBox(height: 10),
        TextButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}

String _status(String value) => switch (value) {
  'PENDING' => 'Pendiente',
  'ACCEPTED' => 'Aceptada',
  'IN_PROGRESS' => 'En curso',
  'COMPLETED' => 'Completada',
  'REJECTED' => 'Rechazada',
  'CANCELLED' => 'Cancelada',
  _ => value,
};
