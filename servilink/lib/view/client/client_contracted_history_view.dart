import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';

class ClientContractedHistoryView extends StatelessWidget {
  const ClientContractedHistoryView({
    super.key,
    required this.profile,
    required this.section,
    required this.specialties,
    required this.providers,
  });

  final ProfileModel? profile;
  final String section;
  final List<SpecialtyModel> specialties;
  final List<Map<String, dynamic>> providers;

  bool get _showSpecialties => section == 'specialties';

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
          AuthenticatedHeader(profile: profile, showBack: true),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    Text(
                      _showSpecialties
                          ? 'Especialidades contratadas'
                          : 'Profesionales contratados',
                      style: const TextStyle(
                        fontSize: AppTypography.pageTitle,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_showSpecialties)
                      if (specialties.isEmpty)
                        const _EmptyHistory(
                          message: 'Aún no has contratado especialidades.',
                        )
                      else
                        ...specialties.map(
                          (specialty) => _HistoryCard(
                            title: specialty.name,
                            subtitle: specialty.description,
                            icon: Icons.home_repair_service_outlined,
                            actionLabel: 'Buscar profesionales',
                            onTap: () => context.push(
                              RouteNames.clientProviders,
                              extra: {
                                'profile': profile,
                                'specialty': specialty.name,
                              },
                            ),
                          ),
                        )
                    else if (providers.isEmpty)
                      const _EmptyHistory(
                        message: 'Aún no has contratado profesionales.',
                      )
                    else
                      ...providers.map((provider) {
                        final user = _relation(provider, 'users');
                        final specialty = _relation(provider, 'specialties');
                        final name =
                            '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
                                .trim();
                        return _HistoryCard(
                          title: name.isEmpty ? 'Profesional' : name,
                          subtitle:
                              '${specialty['name'] ?? 'Especialidad'} · ${provider['experience_years'] ?? 0} años de experiencia',
                          icon: Icons.person_outline,
                          actionLabel: 'Ver profesional',
                          onTap: () => context.push(
                            RouteNames.clientProviderDetail,
                            extra: provider,
                          ),
                        );
                      }),
                  ],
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

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textSecondary),
    ),
  );
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String actionLabel;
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
    child: ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: AppTypography.body,
          color: AppColors.primary,
        ),
      ),
      subtitle: subtitle == null || subtitle!.isEmpty
          ? null
          : Text(
              subtitle!,
              style: const TextStyle(
                fontSize: AppTypography.label,
                color: AppColors.textSecondary,
              ),
            ),
      trailing: Text(
        actionLabel,
        style: const TextStyle(
          fontSize: AppTypography.caption,
          color: AppColors.brandBlue,
        ),
      ),
      onTap: onTap,
    ),
  );
}
