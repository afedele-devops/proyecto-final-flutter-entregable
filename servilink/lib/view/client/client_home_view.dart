import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_breakpoints.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/viewmodel/client/client_home_view_model.dart';

class ClientHomeView extends StatefulWidget {
  const ClientHomeView({super.key, this.profile});

  final ProfileModel? profile;

  @override
  State<ClientHomeView> createState() => _ClientHomeViewState();
}

class _ClientHomeViewState extends State<ClientHomeView> {
  late final ClientHomeViewModel _viewModel = getIt<ClientHomeViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.loadSpecialties(widget.profile?.id);
    _viewModel.loadFeaturedProviders(widget.profile?.id);
    _viewModel.loadRecentOrders(widget.profile?.id);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AuthenticatedHeader(profile: profile),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1440),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                      children: [
                        Text(
                          'Hola, ${profile?.firstName ?? 'María'}',
                          style: const TextStyle(
                            fontSize: AppTypography.pageTitle,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Encuentra ayuda para tu hogar',
                          style: TextStyle(
                            fontSize: AppTypography.label,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const _ServiceSearch(),
                        const SizedBox(height: 10),
                        _SectionTitle(
                          title: 'Especialidades recientes',
                          action: 'Ver todas',
                          onAction: () => context.push(
                            RouteNames.clientContractedHistory,
                            extra: _historyData(
                              profile,
                              section: 'specialties',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Observer(
                          builder: (_) => _DatabaseSection(
                            waiting: _viewModel.loadingSpecialties,
                            error: _viewModel.specialtiesError != null,
                            onRetry: () =>
                                _viewModel.retrySpecialties(profile?.id),
                            empty: _viewModel.specialties.isEmpty,
                            emptyText: 'Aún no has contratado ningún servicio.',
                            child: _SpecialtyRow(
                              items: _viewModel.specialties
                                  .take(3)
                                  .toList(growable: false),
                              onSpecialtySelected: (specialty) => context.push(
                                RouteNames.clientProviders,
                                extra: {
                                  'profile': profile,
                                  'specialty': specialty.name,
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _SectionTitle(
                          title: 'Profesionales recientes',
                          action: 'Ver todos',
                          onAction: () => context.push(
                            RouteNames.clientContractedHistory,
                            extra: _historyData(profile, section: 'providers'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Observer(
                          builder: (_) => _DatabaseSection(
                            waiting: _viewModel.loadingProviders,
                            error: _viewModel.providersError != null,
                            onRetry: () =>
                                _viewModel.retryProviders(profile?.id),
                            empty: _viewModel.featuredProviders.isEmpty,
                            emptyText: 'Aún no hay profesionales disponibles.',
                            child: _AdaptiveCardGrid(
                              children: _viewModel.featuredProviders
                                  .take(3)
                                  .map(
                                    (row) => _ProviderCard(
                                      data: row,
                                      onTap: () => context.push(
                                        RouteNames.clientProviderDetail,
                                        extra: row,
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _SectionTitle(
                          title: 'Solicitudes recientes',
                          action: 'Ver todas',
                          onAction: () => context.push(
                            RouteNames.clientServiceOrders,
                            extra: profile,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Observer(
                          builder: (_) => _DatabaseSection(
                            waiting: _viewModel.loadingOrders,
                            error: _viewModel.ordersError != null,
                            onRetry: () => _viewModel.retryOrders(profile?.id),
                            empty: _viewModel.recentOrders.isEmpty,
                            emptyText: 'Todavía no tienes solicitudes.',
                            child: _AdaptiveCardGrid(
                              children: _viewModel.recentOrders
                                  .take(3)
                                  .map(
                                    (row) => _RequestCard(
                                      data: row,
                                      onTap: () => context.push(
                                        RouteNames.clientServiceOrderDetail,
                                        extra: {
                                          'request': row,
                                          'profile': profile,
                                        },
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ClientBottomNavigationBar(
              profile: profile,
              selectedRoute: RouteNames.clientHome,
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _historyData(
    ProfileModel? profile, {
    required String section,
  }) => {
    'profile': profile,
    'section': section,
    'specialties': _viewModel.specialties.toList(growable: false),
    'providers': _viewModel.featuredProviders.toList(growable: false),
  };
}

String _initial(String value) =>
    value.isEmpty ? '' : value.substring(0, 1).toUpperCase();

String _statusLabel(String? value) => switch (value) {
  'PENDING' => 'Pendiente',
  'ACCEPTED' => 'Aceptada',
  'IN_PROGRESS' => 'En curso',
  'COMPLETED' => 'Completada',
  'CANCELLED' => 'Cancelada',
  'REJECTED' => 'Rechazada',
  _ => 'Solicitud',
};

String _ratingText(Object? value) {
  if (value is! List || value.isEmpty) return 'Sin opiniones todavía';
  final scores = value
      .whereType<Map<String, dynamic>>()
      .map((row) => (row['score'] as num?)?.toDouble())
      .whereType<double>()
      .toList();
  if (scores.isEmpty) return 'Sin opiniones todavía';
  final average = scores.reduce((a, b) => a + b) / scores.length;
  return '★ ${average.toStringAsFixed(1)} · ${scores.length} opiniones';
}

class _DatabaseSection extends StatelessWidget {
  const _DatabaseSection({
    required this.waiting,
    required this.error,
    required this.empty,
    required this.emptyText,
    required this.child,
    this.onRetry,
  });

  final bool waiting;
  final bool error;
  final bool empty;
  final String emptyText;
  final Widget child;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (waiting) return const LinearProgressIndicator();
    if (error) {
      return TextButton(
        onPressed: onRetry,
        child: const Text('No se pudieron cargar estos datos. Reintentar.'),
      );
    }
    if (empty) {
      return Text(
        emptyText,
        style: const TextStyle(color: AppColors.textSecondary),
      );
    }
    return child;
  }
}

class _ServiceSearch extends StatelessWidget {
  const _ServiceSearch();

  @override
  Widget build(BuildContext context) {
    final useLargeMobileText = MediaQuery.sizeOf(context).width >= 600;
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(width: 18),
          Icon(Icons.search, size: 20, color: AppColors.textSecondary),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              '¿Qué servicio necesitas?',
              style: TextStyle(
                fontSize: useLargeMobileText
                    ? AppTypography.bodyCompact
                    : AppTypography.captionEmphasis,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final useLargeMobileText = MediaQuery.sizeOf(context).width >= 600;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: useLargeMobileText
                ? AppTypography.sectionTitle
                : AppTypography.body,
          ),
        ),
        const Spacer(),
        if (action != null)
          InkWell(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                action!,
                style: TextStyle(
                  color: AppColors.brandBlue,
                  fontSize: useLargeMobileText
                      ? AppTypography.label
                      : AppTypography.caption,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SpecialtyRow extends StatelessWidget {
  const _SpecialtyRow({required this.items, required this.onSpecialtySelected});

  final List<SpecialtyModel> items;
  final ValueChanged<SpecialtyModel> onSpecialtySelected;

  IconData _icon(String value) => switch (value.toLowerCase()) {
    'electricista' || 'electricidad' => Icons.electrical_services,
    'plomero' || 'plomería' => Icons.plumbing,
    'limpieza' => Icons.cleaning_services,
    _ => Icons.home_repair_service_outlined,
  };

  @override
  Widget build(BuildContext context) => ResponsiveBuilder(
    breakpoints: AppBreakpoints.screen,
    xs: (context) => _buildGrid(context, 2),
    sm: (context) => _buildGrid(context, 3),
    md: (context) => _buildGrid(context, 4),
    lg: (context) => _buildGrid(context, 4),
    xl: (context) => _buildGrid(context, 4),
    xxl: (context) => _buildGrid(context, 4),
  );

  Widget _buildGrid(BuildContext context, int columns) {
    final useLargeMobileText = MediaQuery.sizeOf(context).width > 600;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: 88,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: () => onSpecialtySelected(items[index]),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _icon(items[index].name),
                  size: 21,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 5),
                Text(
                  items[index].name,
                  style: TextStyle(
                    fontSize: useLargeMobileText
                        ? AppTypography.label
                        : AppTypography.caption,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdaptiveCardGrid extends StatelessWidget {
  const _AdaptiveCardGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ResponsiveBuilder(
    breakpoints: AppBreakpoints.screen,
    xs: (context) => _buildGrid(context, 1),
    sm: (context) => _buildGrid(context, 2),
    md: (context) => _buildGrid(context, 3),
    lg: (context) => _buildGrid(context, 3),
    xl: (context) => _buildGrid(context, 3),
    xxl: (context) => _buildGrid(context, 3),
  );

  Widget _buildGrid(BuildContext context, int columns) => LayoutBuilder(
    builder: (context, constraints) {
      final spacing = 12.0;
      final itemWidth =
          (constraints.maxWidth - spacing * (columns - 1)) / columns;
      return Wrap(
        spacing: spacing,
        runSpacing: 10,
        children: [
          for (final child in children)
            SizedBox(width: itemWidth, child: child),
        ],
      );
    },
  );
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({required this.data, this.onTap});

  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  Map<String, dynamic> _relation(String key) {
    final value = data[key];
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is List &&
        value.isNotEmpty &&
        value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return const {};
  }

  @override
  Widget build(BuildContext context) {
    final useLargeMobileText = MediaQuery.sizeOf(context).width >= 600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: AppColors.avatarBackground,
                  child: Text(
                    '${_initial(_relation('users')['first_name'] as String? ?? '')}${_initial(_relation('users')['last_name'] as String? ?? '')}',
                    style: const TextStyle(
                      color: AppColors.brandBlue,
                      fontSize: AppTypography.captionEmphasis,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_relation('users')['first_name'] ?? ''} ${_relation('users')['last_name'] ?? ''}',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: useLargeMobileText
                              ? AppTypography.cardTitleWide
                              : AppTypography.body,
                        ),
                      ),
                      Text(
                        '${_relation('specialties')['name'] ?? 'Profesional'} · ${data['experience_years'] ?? 0} años de experiencia',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: useLargeMobileText
                              ? AppTypography.label
                              : AppTypography.caption,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              _ratingText(data['ratings']),
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: useLargeMobileText
                    ? AppTypography.label
                    : AppTypography.caption,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ver detalle',
                style: TextStyle(
                  color: AppColors.brandBlue,
                  fontSize: useLargeMobileText
                      ? AppTypography.label
                      : AppTypography.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.data, this.onTap});

  final Map<String, dynamic> data;
  final VoidCallback? onTap;

  Map<String, dynamic> _relation(String key) {
    final value = data[key];
    if (value is Map<String, dynamic>) return value;
    if (value is List &&
        value.isNotEmpty &&
        value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return const {};
  }

  @override
  Widget build(BuildContext context) {
    final useLargeMobileText = MediaQuery.sizeOf(context).width >= 600;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.pendingStatusBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _statusLabel(data['status'] as String?),
                style: TextStyle(
                  fontSize: useLargeMobileText
                      ? AppTypography.captionEmphasis
                      : AppTypography.caption,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              data['description'] as String? ?? 'Solicitud de servicio',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: useLargeMobileText
                    ? AppTypography.body
                    : AppTypography.bodyCompact,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_relation('providers')['users']?['first_name'] ?? ''} ${_relation('providers')['users']?['last_name'] ?? ''} · ${_relation('specialties')['name'] ?? ''}',
              style: TextStyle(
                fontSize: useLargeMobileText
                    ? AppTypography.label
                    : AppTypography.caption,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ver solicitud',
                style: TextStyle(
                  color: AppColors.brandBlue,
                  fontSize: useLargeMobileText
                      ? AppTypography.label
                      : AppTypography.caption,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
