import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/app_router.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/provider_bottom_navigation_bar.dart';
import 'package:servilink/viewmodel/provider/provider_home_view_model.dart';

class ProviderHomeView extends StatefulWidget {
  const ProviderHomeView({super.key, this.profile});

  final ProfileModel? profile;

  @override
  State<ProviderHomeView> createState() => _ProviderHomeViewState();
}

class _ProviderHomeViewState extends State<ProviderHomeView> with RouteAware {
  late final ProviderHomeViewModel _viewModel = getIt<ProviderHomeViewModel>();
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _viewModel.loadDashboard(widget.profile?.id);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    if (_route != null) providerHomeRouteObserver.unsubscribe(this);
    _route = route;
    if (route != null) providerHomeRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    _viewModel.loadDashboard(widget.profile?.id);
  }

  @override
  void dispose() {
    providerHomeRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 56,
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  if (!kIsWeb) ...[
                    Image.asset(
                      'assets/images/servilink-mark.png',
                      width: 36,
                      height: 36,
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'ServiLink',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppTypography.titleSmall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const Spacer(),
                  const Icon(
                    Icons.notifications_none,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 18),
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: AppColors.avatarBackground,
                    child: Text(
                      profile == null
                          ? 'AG'
                          : '${_providerInitial(profile.firstName)}${_providerInitial(profile.lastName)}',
                      style: const TextStyle(
                        color: AppColors.brandBlue,
                        fontSize: AppTypography.captionEmphasis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Observer(
                builder: (context) {
                  if (_viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_viewModel.errorMessage != null) {
                    return Center(
                      child: TextButton(
                        onPressed: () => _viewModel.loadDashboard(profile?.id),
                        child: Text(_viewModel.errorMessage!),
                      ),
                    );
                  }
                  final pending = _viewModel.pendingOrders;
                  final active = _viewModel.activeOrders;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    children: [
                      Text(
                        'Hola, ${profile?.firstName ?? ''}',
                        style: const TextStyle(
                          fontSize: AppTypography.pageTitle,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Este es el resumen de tu actividad',
                        style: TextStyle(
                          fontSize: AppTypography.label,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _ProviderStats(
                        pendingCount: _viewModel.pendingCount,
                        activeCount: _viewModel.activeCount,
                        onPendingTap: () => context.go(
                          RouteNames.providerServiceOrders,
                          extra: {'profile': profile, 'status': 'PENDING'},
                        ),
                        onActiveTap: () => context.go(
                          RouteNames.providerServiceOrders,
                          extra: {'profile': profile, 'status': 'IN_PROGRESS'},
                        ),
                      ),
                      const SizedBox(height: 18),
                      const _ProviderSectionTitle('Nuevas solicitudes'),
                      const SizedBox(height: 12),
                      if (pending.isEmpty)
                        const Text(
                          'No tienes solicitudes pendientes.',
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        ...pending.map(
                          (row) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _IncomingRequestCard(
                              data: row,
                              profile: profile,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      const _ProviderSectionTitle('Trabajos en curso'),
                      const SizedBox(height: 12),
                      if (active.isEmpty)
                        const Text(
                          'No tienes trabajos en curso.',
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        ...active.map(
                          (row) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _OngoingWorkCard(
                              data: row,
                              profile: profile,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            ProviderBottomNavigationBar(
              profile: profile,
              selected: RouteNames.providerHome,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderStats extends StatelessWidget {
  const _ProviderStats({
    required this.pendingCount,
    required this.activeCount,
    required this.onPendingTap,
    required this.onActiveTap,
  });

  final int pendingCount;
  final int activeCount;
  final VoidCallback onPendingTap;
  final VoidCallback onActiveTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: InkWell(
          onTap: onPendingTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 98,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$pendingCount',
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: AppTypography.displaySmall,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Solicitudes pendientes',
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: AppTypography.caption,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: InkWell(
          onTap: onActiveTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 98,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$activeCount',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppTypography.displaySmall,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Trabajo en curso',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppTypography.caption,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _ProviderSectionTitle extends StatelessWidget {
  const _ProviderSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      title,
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: AppTypography.body,
      ),
    ),
  );
}

class _IncomingRequestCard extends StatelessWidget {
  const _IncomingRequestCard({required this.data, required this.profile});

  final Map<String, dynamic> data;
  final ProfileModel? profile;

  Map<String, dynamic> get _client => _asMap(data['users']);
  Map<String, dynamic> get _specialty => _asMap(data['specialties']);

  void _openDetail(BuildContext context) => context.push(
    RouteNames.providerServiceOrderDetail,
    extra: {'request': data, 'profile': profile},
  );

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () => _openDetail(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Chip(
              label: Text(
                'Pendiente',
                style: TextStyle(fontSize: AppTypography.caption),
              ),
              backgroundColor: AppColors.pendingStatusBackground,
              visualDensity: VisualDensity.compact,
              side: BorderSide.none,
            ),
            const SizedBox(height: 4),
            Text(
              data['description'] as String? ?? 'Solicitud',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppTypography.body,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${_client['first_name'] ?? ''} ${_client['last_name'] ?? ''}',
              style: const TextStyle(fontSize: AppTypography.captionEmphasis),
            ),
            const SizedBox(height: 9),
            Text(
              data['address'] as String? ?? '',
              style: const TextStyle(
                fontSize: AppTypography.caption,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Recibida · ${_specialty['name'] ?? 'Servicio'}',
              style: const TextStyle(
                fontSize: AppTypography.caption,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Ver detalle →',
                style: TextStyle(
                  color: AppColors.brandBlue,
                  fontSize: AppTypography.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _OngoingWorkCard extends StatelessWidget {
  const _OngoingWorkCard({required this.data, required this.profile});

  final Map<String, dynamic> data;
  final ProfileModel? profile;

  void _openDetail(BuildContext context) => context.push(
    RouteNames.providerServiceOrderDetail,
    extra: {'request': data, 'profile': profile},
  );

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () => _openDetail(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(
                'En curso',
                style: TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.brandBlue,
                ),
              ),
              backgroundColor: AppColors.inProgressStatusBackground,
              visualDensity: VisualDensity.compact,
              side: BorderSide.none,
            ),
            SizedBox(height: 4),
            Text(
              data['description'] as String? ?? 'Trabajo en curso',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppTypography.body,
              ),
            ),
            SizedBox(height: 7),
            Text(
              '${_asMap(data['users'])['first_name'] ?? ''} ${_asMap(data['users'])['last_name'] ?? ''}',
              style: const TextStyle(
                fontSize: AppTypography.caption,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 22),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Ver detalle →',
                style: TextStyle(
                  color: AppColors.brandBlue,
                  fontSize: AppTypography.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _providerInitial(String value) =>
    value.isEmpty ? '' : value.substring(0, 1).toUpperCase();

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is List &&
      value.isNotEmpty &&
      value.first is Map<String, dynamic>) {
    return value.first as Map<String, dynamic>;
  }
  return const {};
}
