import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';

class ProviderDetailView extends StatelessWidget {
  const ProviderDetailView({super.key, required this.provider, this.profile});

  final Map<String, dynamic> provider;
  final ProfileModel? profile;

  Map<String, dynamic> _relation(String key) {
    final value = provider[key];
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
    final user = _relation('users');
    final specialty = _relation('specialties');
    final ratings = provider['ratings'] as List? ?? const [];
    final scores = ratings
        .whereType<Map>()
        .map((row) => (row['score'] as num?)?.toDouble())
        .whereType<double>()
        .toList();
    final average = scores.isEmpty
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;
    final name = '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
        .trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AuthenticatedHeader(profile: profile),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: AppTypography.titleMedium,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            specialty['name'] as String? ?? 'Profesional',
                            style: const TextStyle(
                              fontSize: AppTypography.label,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            average == null
                                ? 'Sin calificaciones'
                                : '★ ${average.toStringAsFixed(1).replaceAll('.', ',')} · ${scores.length} opiniones',
                            style: TextStyle(
                              fontSize: AppTypography.label,
                              color: average == null
                                  ? AppColors.textSecondary
                                  : AppColors.secondary,
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => context.push(
                                RouteNames.clientProviderReviews,
                                extra: {
                                  'provider': provider,
                                  'profile': profile,
                                },
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.brandBlue,
                                backgroundColor: AppColors.secondarySurface,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: const StadiumBorder(),
                              ),
                              icon: const Icon(Icons.star_outline, size: 18),
                              label: const Text('Ver reseñas'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Sobre mí',
                            style: TextStyle(
                              fontSize: AppTypography.titleSmall,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            provider['description'] as String? ?? 'Este profesional aún no agregó una descripción.',
                            style: const TextStyle(
                              fontSize: AppTypography.bodyCompact,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${provider['experience_years'] ?? 0} años de experiencia',
                            style: const TextStyle(
                              fontSize: AppTypography.label,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => context.push(
                                RouteNames.clientCreateServiceOrder,
                                extra: {
                                  'provider': provider,
                                  'profile': profile,
                                },
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Solicitar servicio'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ClientBottomNavigationBar(
              profile: profile,
              selectedRoute: RouteNames.clientProviders,
            ),
          ],
        ),
      ),
    );
  }
}
