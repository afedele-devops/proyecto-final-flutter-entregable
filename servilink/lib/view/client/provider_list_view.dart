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
import 'package:servilink/viewmodel/client/provider_search_view_model.dart';

class ProviderListView extends StatefulWidget {
  const ProviderListView({super.key, this.profile, this.initialSpecialty});

  final ProfileModel? profile;
  final String? initialSpecialty;

  @override
  State<ProviderListView> createState() => _ProviderListViewState();
}

class _ProviderListViewState extends State<ProviderListView> {
  late final ProviderSearchViewModel _viewModel =
      getIt<ProviderSearchViewModel>();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.selectSpecialty(widget.initialSpecialty);
    _viewModel.loadProviders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            child: LayoutBuilder(
              builder: (context, constraints) => Observer(
                builder: (context) {
                  if (_viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_viewModel.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_viewModel.errorMessage!),
                          TextButton(
                            onPressed: _viewModel.loadProviders,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }
                  final filtered = _viewModel.filteredProviders;

                  final searchField = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Buscar por nombre', style: _labelStyle),
                      const SizedBox(height: 7),
                      TextField(
                        controller: _searchController,
                        onChanged: _viewModel.updateSearch,
                        style: const TextStyle(
                          fontSize: AppTypography.body,
                          color: AppColors.textPrimary,
                        ),
                        cursorColor: AppColors.brandBlue,
                        decoration: _inputDecoration(''),
                      ),
                    ],
                  );
                  final specialtyField = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Especialidad', style: _labelStyle),
                      const SizedBox(height: 7),
                      DropdownButtonFormField<String?>(
                        initialValue: _viewModel.selectedSpecialty,
                        style: const TextStyle(
                          fontSize: AppTypography.body,
                          color: AppColors.textPrimary,
                        ),
                        decoration: _inputDecoration('Todas'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Todas'),
                          ),
                          ..._viewModel.specialties.map(
                            (name) => DropdownMenuItem<String?>(
                              value: name,
                              child: Text(name),
                            ),
                          ),
                        ],
                        onChanged: _viewModel.selectSpecialty,
                      ),
                    ],
                  );

                  Widget buildLayout(
                    BuildContext layoutContext, {
                    required bool filtersInRow,
                    required int columns,
                  }) {
                    final availableWidth = constraints.maxWidth < 1440
                        ? constraints.maxWidth
                        : 1440.0;
                    final cardWidth =
                        (availableWidth - 40 - 12 * (columns - 1)) / columns;

                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1440),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                          children: [
                            const Text(
                              'Encuentra profesionales',
                              style: TextStyle(
                                fontSize: AppTypography.pageTitle,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (filtersInRow)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: searchField),
                                  const SizedBox(width: 16),
                                  Expanded(child: specialtyField),
                                ],
                              )
                            else ...[
                              searchField,
                              const SizedBox(height: 10),
                              specialtyField,
                            ],
                            const SizedBox(height: 12),
                            if (filtered.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Text(
                                  'No hay profesionales que coincidan con la búsqueda.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            else
                              Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                children: filtered
                                    .map((row) {
                                      return SizedBox(
                                        width: cardWidth,
                                        child: _ProviderCard(
                                          row: row,
                                          user: _relation(row, 'users'),
                                          specialty: _relation(
                                            row,
                                            'specialties',
                                          ),
                                          onTap: () => layoutContext.push(
                                            RouteNames.clientProviderDetail,
                                            extra: row,
                                          ),
                                        ),
                                      );
                                    })
                                    .toList(growable: false),
                              ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ResponsiveBuilder(
                    breakpoints: AppBreakpoints.screen,
                    xs: (context) =>
                        buildLayout(context, filtersInRow: false, columns: 1),
                    sm: (context) =>
                        buildLayout(context, filtersInRow: true, columns: 2),
                    md: (context) =>
                        buildLayout(context, filtersInRow: true, columns: 3),
                    lg: (context) =>
                        buildLayout(context, filtersInRow: true, columns: 3),
                    xl: (context) =>
                        buildLayout(context, filtersInRow: true, columns: 3),
                    xxl: (context) =>
                        buildLayout(context, filtersInRow: true, columns: 3),
                  );
                },
              ),
            ),
          ),
          ClientBottomNavigationBar(
            profile: widget.profile,
            selectedRoute: RouteNames.clientProviders,
          ),
        ],
      ),
    ),
  );
}

const _labelStyle = TextStyle(
  fontSize: AppTypography.label,
  fontWeight: FontWeight.w600,
  color: AppColors.textSecondary,
);

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: AppColors.surface,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.border),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.brandBlue, width: 1.5),
  ),
);

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.row,
    required this.user,
    required this.specialty,
    required this.onTap,
  });
  final Map<String, dynamic> row;
  final Map<String, dynamic> user;
  final Map<String, dynamic> specialty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratings = row['ratings'] as List? ?? const [];
    final scores = ratings
        .whereType<Map>()
        .map((r) => (r['score'] as num?)?.toDouble())
        .whereType<double>()
        .toList();
    final average = scores.isEmpty
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: AppColors.border),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}',
                style: const TextStyle(
                  fontSize: AppTypography.body,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${specialty['name'] ?? 'Profesional'} · ${row['experience_years'] ?? 0} años de experiencia',
                style: const TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                average == null
                    ? 'Sin calificaciones'
                    : '★ ${average.toStringAsFixed(1).replaceAll('.', ',')} · ${scores.length} opiniones',
                style: TextStyle(
                  fontSize: AppTypography.caption,
                  color: average == null
                      ? AppColors.textSecondary
                      : AppColors.secondary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ver profesional',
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
