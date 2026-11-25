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

class ProviderHistoryView extends StatefulWidget {
  const ProviderHistoryView({super.key, this.profile});
  final ProfileModel? profile;
  @override
  State<ProviderHistoryView> createState() => _ProviderHistoryViewState();
}

class _ProviderHistoryViewState extends State<ProviderHistoryView> {
  late final ProviderServiceOrdersViewModel _viewModel =
      getIt<ProviderServiceOrdersViewModel>();
  @override
  void initState() {
    super.initState();
    _viewModel.loadProviderOrders(widget.profile?.id, status: 'COMPLETED');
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
                  return Center(
                    child: TextButton(
                      onPressed: () =>
                          _viewModel.loadProviderOrders(widget.profile?.id),
                      child: Text(_viewModel.errorMessage!),
                    ),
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
                          'Historial',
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
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'COMPLETED',
                              child: Text('Completadas'),
                            ),
                            DropdownMenuItem(
                              value: 'REJECTED',
                              child: Text('Rechazadas'),
                            ),
                            DropdownMenuItem(
                              value: 'CANCELLED',
                              child: Text('Canceladas'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              _viewModel.loadProviderOrders(
                                widget.profile?.id,
                                status: value,
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        if (rows.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 20),
                            child: Text(
                              'No hay solicitudes para este estado.',
                              style: TextStyle(
                                fontSize: AppTypography.label,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          ...rows.map(
                            (row) =>
                                _HistoryCard(row: row, profile: widget.profile),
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
            selected: RouteNames.providerHistory,
          ),
        ],
      ),
    ),
  );
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.row, required this.profile});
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
    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(top: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => context.push(
          RouteNames.providerServiceOrderDetail,
          extra: {'request': row, 'profile': profile},
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                label: Text(
                  _filterLabel(row['status'] as String? ?? ''),
                  style: const TextStyle(fontSize: AppTypography.caption),
                ),
                backgroundColor: AppColors.pendingStatusBackground,
                visualDensity: VisualDensity.compact,
                side: BorderSide.none,
              ),
              Text(
                row['description'] as String? ?? '',
                style: const TextStyle(
                  fontSize: AppTypography.body,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${client['first_name'] ?? ''} ${client['last_name'] ?? ''} · ${_map(row['specialties'])['name'] ?? ''}',
                style: const TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Creada: ${_formatDate(row['created_at'] as String?)}',
                style: const TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ver solicitud',
                style: TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.brandBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _filterLabel(String value) => switch (value) {
  'COMPLETED' => 'Completada',
  'REJECTED' => 'Rechazada',
  'CANCELLED' => 'Cancelada',
  _ => value,
};
String _formatDate(String? value) {
  final date = value == null ? null : DateTime.tryParse(value)?.toLocal();
  return date == null ? '—' : '${date.day}/${date.month}/${date.year}';
}
