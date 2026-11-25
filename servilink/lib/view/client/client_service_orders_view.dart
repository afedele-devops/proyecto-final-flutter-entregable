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
import 'package:servilink/viewmodel/client/client_service_orders_view_model.dart';

class ClientServiceOrdersView extends StatefulWidget {
  const ClientServiceOrdersView({super.key, this.profile});
  final ProfileModel? profile;

  @override
  State<ClientServiceOrdersView> createState() =>
      _ClientServiceOrdersViewState();
}

class _ClientServiceOrdersViewState extends State<ClientServiceOrdersView> {
  late final ClientServiceOrdersViewModel _viewModel =
      getIt<ClientServiceOrdersViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.loadClientRequests(widget.profile?.id);
  }

  Map<String, dynamic> _relation(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is Map<String, dynamic>) return value;
    if (value is List &&
        value.isNotEmpty &&
        value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return const {};
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Column(
        children: [
          AuthenticatedHeader(profile: widget.profile),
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
                          _viewModel.loadClientRequests(widget.profile?.id),
                      child: Text(_viewModel.errorMessage!),
                    ),
                  );
                }
                final rows = _viewModel.filteredRequests;
                return ResponsiveBuilder(
                  breakpoints: AppBreakpoints.screen,
                  xs: (context) => _buildOrdersContent(
                    context,
                    rows,
                    columns: 1,
                    filterInRow: false,
                  ),
                  sm: (context) => _buildOrdersContent(
                    context,
                    rows,
                    columns: 2,
                    filterInRow: true,
                  ),
                  md: (context) => _buildOrdersContent(
                    context,
                    rows,
                    columns: 3,
                    filterInRow: true,
                  ),
                  lg: (context) => _buildOrdersContent(
                    context,
                    rows,
                    columns: 3,
                    filterInRow: true,
                  ),
                  xl: (context) => _buildOrdersContent(
                    context,
                    rows,
                    columns: 3,
                    filterInRow: true,
                  ),
                  xxl: (context) => _buildOrdersContent(
                    context,
                    rows,
                    columns: 3,
                    filterInRow: true,
                  ),
                );
              },
            ),
          ),
          ClientBottomNavigationBar(
            profile: widget.profile,
            selectedRoute: RouteNames.clientServiceOrders,
          ),
        ],
      ),
    ),
  );

  Widget _buildOrdersContent(
    BuildContext context,
    List<Map<String, dynamic>> rows, {
    required int columns,
    required bool filterInRow,
  }) {
    final statusFilter = DropdownButtonFormField<String>(
      initialValue: _viewModel.statusFilter,
      style: const TextStyle(
        fontSize: AppTypography.body,
        color: AppColors.textPrimary,
      ),
      dropdownColor: AppColors.surface,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.brandBlue, width: 1.5),
        ),
      ),
      items:
          const [
                'Todos',
                'Pendiente',
                'Aceptada',
                'En curso',
                'Completada',
                'Cancelada',
                'Rechazada',
              ]
              .map(
                (label) => DropdownMenuItem(value: label, child: Text(label)),
              )
              .toList(),
      onChanged: (value) {
        if (value != null) _viewModel.selectStatusFilter(value);
      },
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1440),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          children: [
            const Text(
              'Mis solicitudes',
              style: TextStyle(
                fontSize: AppTypography.pageTitle,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            if (filterInRow)
              Row(
                children: [
                  const Text('Estado', style: _filterLabelStyle),
                  const SizedBox(width: 16),
                  Expanded(child: statusFilter),
                ],
              )
            else ...[
              const Text('Estado', style: _filterLabelStyle),
              const SizedBox(height: 7),
              statusFilter,
            ],
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  _viewModel.requests.isEmpty
                      ? 'Todavía no tienes solicitudes.'
                      : 'No hay solicitudes con este estado.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 12.0;
                  final cardWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: 10,
                    children: rows
                        .map((row) {
                          final provider = _relation(row, 'providers');
                          final user = _relation(provider, 'users');
                          final specialty = _relation(row, 'specialties');
                          return SizedBox(
                            width: cardWidth,
                            child: _RequestCard(
                              row: row,
                              providerName:
                                  '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
                                      .trim(),
                              specialty: specialty['name'] as String? ?? '',
                              onTap: () => context.push(
                                RouteNames.clientServiceOrderDetail,
                                extra: {
                                  'request': row,
                                  'profile': widget.profile,
                                },
                              ),
                            ),
                          );
                        })
                        .toList(growable: false),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

const _filterLabelStyle = TextStyle(
  fontSize: AppTypography.label,
  fontWeight: FontWeight.w600,
  color: AppColors.textSecondary,
);

String _statusLabel(String? status) => switch (status) {
  'PENDING' => 'Pendiente',
  'ACCEPTED' => 'Aceptada',
  'IN_PROGRESS' => 'En curso',
  'COMPLETED' => 'Completada',
  'CANCELLED' => 'Cancelada',
  'REJECTED' => 'Rechazada',
  _ => 'Solicitud',
};

String _dateLabel(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
  if (date == null) return '—';
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.row,
    required this.providerName,
    required this.specialty,
    required this.onTap,
  });
  final Map<String, dynamic> row;
  final String providerName;
  final String specialty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    color: AppColors.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(13),
      side: const BorderSide(color: AppColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.pendingStatusBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _statusLabel(row['status'] as String?),
                style: const TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              row['description'] as String? ?? 'Solicitud de servicio',
              style: const TextStyle(
                fontSize: AppTypography.body,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$providerName · $specialty',
              style: const TextStyle(
                fontSize: AppTypography.caption,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Creada: ${_dateLabel(row['created_at'])}',
              style: const TextStyle(
                fontSize: AppTypography.caption,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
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
