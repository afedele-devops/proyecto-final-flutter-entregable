import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/repository/rating_repository.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/viewmodel/client/client_service_orders_view_model.dart';

class ClientServiceOrderDetailView extends StatefulWidget {
  const ClientServiceOrderDetailView({
    super.key,
    required this.request,
    this.profile,
  });
  final Map<String, dynamic> request;
  final ProfileModel? profile;

  @override
  State<ClientServiceOrderDetailView> createState() =>
      _ClientServiceOrderDetailViewState();
}

class _ClientServiceOrderDetailViewState
    extends State<ClientServiceOrderDetailView> {
  late final ClientServiceOrdersViewModel _viewModel =
      getIt<ClientServiceOrdersViewModel>();
  late final RatingRepository _ratingRepository = getIt<RatingRepository>();
  bool _isCheckingRating = false;
  bool _hasExistingRating = false;

  @override
  void initState() {
    super.initState();
    if (widget.request['status'] == 'COMPLETED') _checkExistingRating();
  }

  Future<void> _checkExistingRating() async {
    final requestId = widget.request['id'] as String?;
    if (requestId == null) return;
    setState(() => _isCheckingRating = true);
    try {
      final rating = await _ratingRepository.getServiceOrderRating(requestId);
      if (mounted) setState(() => _hasExistingRating = rating != null);
    } catch (_) {
      // The rating form performs its own check and exposes a retry if needed.
    } finally {
      if (mounted) setState(() => _isCheckingRating = false);
    }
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

  Future<void> _cancel() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar solicitud'),
        content: const Text('¿Quieres cancelar esta solicitud?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar solicitud'),
          ),
        ],
      ),
    );
    if (accepted != true) return;
    final success = await _viewModel.cancelRequest(
      widget.request['id'] as String,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Solicitud cancelada.')));
      context.go(RouteNames.clientServiceOrders, extra: widget.profile);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudo cancelar la solicitud.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = _relation(widget.request, 'providers');
    final user = _relation(provider, 'users');
    final specialty = _relation(widget.request, 'specialties');
    final status = widget.request['status'] as String? ?? '';
    final canCancel = status == 'PENDING' || status == 'ACCEPTED';
    final isCompleted = status == 'COMPLETED';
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
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      const Text(
                        'Detalle de solicitud',
                        style: TextStyle(
                          fontSize: AppTypography.pageTitle,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _StatusBadge(status: status),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        color: AppColors.surface,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(13),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cliente: ${widget.profile?.firstName ?? ''} ${widget.profile?.lastName ?? ''}'
                                    .trim(),
                                style: const TextStyle(
                                  fontSize: AppTypography.label,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Profesional: ${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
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
                      const SizedBox(height: 8),
                      Text(
                        widget.request['description'] as String? ?? '',
                        style: const TextStyle(
                          fontSize: AppTypography.body,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dirección: ${widget.request['address'] ?? ''}',
                        style: const TextStyle(
                          fontSize: AppTypography.label,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Creada: ${_date(widget.request['created_at'])}',
                        style: const TextStyle(
                          fontSize: AppTypography.caption,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (canCancel || isCompleted) ...[
                        const SizedBox(height: 20),
                        Observer(
                          builder: (_) => SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed:
                                  _viewModel.isSubmitting || _isCheckingRating
                                  ? null
                                  : isCompleted
                                  ? () => context.push(
                                      RouteNames.clientRateServiceOrder,
                                      extra: {
                                        'request': widget.request,
                                        'profile': widget.profile,
                                      },
                                    )
                                  : _cancel,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                minimumSize: const Size.fromHeight(46),
                              ),
                              child: _viewModel.isSubmitting
                                  ? const SizedBox(
                                      width: 19,
                                      height: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      isCompleted
                                          ? _isCheckingRating
                                                ? 'Comprobando calificación...'
                                                : _hasExistingRating
                                                ? 'Editar calificación'
                                                : 'Calificar servicio'
                                          : 'Cancelar solicitud',
                                    ),
                            ),
                          ),
                        ),
                      ],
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.pendingStatusBackground,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      _status(status),
      style: const TextStyle(
        fontSize: AppTypography.caption,
        color: AppColors.textPrimary,
      ),
    ),
  );
}

String _status(String value) => switch (value) {
  'PENDING' => 'Pendiente',
  'ACCEPTED' => 'Aceptada',
  'IN_PROGRESS' => 'En curso',
  'COMPLETED' => 'Completada',
  'CANCELLED' => 'Cancelada',
  'REJECTED' => 'Rechazada',
  _ => 'Solicitud',
};

String _date(Object? raw) {
  final value = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
  if (value == null) return '—';
  return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}
