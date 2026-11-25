import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/viewmodel/client/provider_reviews_view_model.dart';
import 'package:servilink/view/shared/navigation/provider_bottom_navigation_bar.dart';

class ProviderReviewsView extends StatefulWidget {
  const ProviderReviewsView({
    super.key,
    required this.provider,
    this.profile,
    this.title = 'Reseñas',
    this.isProviderView = false,
  });

  final Map<String, dynamic> provider;
  final ProfileModel? profile;
  final String title;
  final bool isProviderView;

  @override
  State<ProviderReviewsView> createState() => _ProviderReviewsViewState();
}

class _ProviderReviewsViewState extends State<ProviderReviewsView> {
  late final ProviderReviewsViewModel _viewModel =
      getIt<ProviderReviewsViewModel>();

  Map<String, dynamic> _relation(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is List &&
        value.isNotEmpty &&
        value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return const {};
  }

  @override
  void initState() {
    super.initState();
    _viewModel.loadReviews(widget.provider['id'] as String?);
  }

  @override
  Widget build(BuildContext context) {
    final user = _relation(widget.provider['users']);
    final specialty = _relation(widget.provider['specialties']);
    final providerName =
        '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AuthenticatedHeader(
              profile: widget.profile,
              showBack: true,
              fallbackInitials: widget.isProviderView ? 'AG' : 'ML',
            ),
            Expanded(
              child: Observer(
                builder: (_) {
                  if (_viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_viewModel.errorMessage != null) {
                    return Center(
                      child: TextButton(
                        onPressed: () => _viewModel.loadReviews(
                          widget.provider['id'] as String?,
                        ),
                        child: Text(_viewModel.errorMessage!),
                      ),
                    );
                  }

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.title,
                                  style: const TextStyle(
                                    fontSize: AppTypography.pageTitle,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _ProviderSummary(
                            name: providerName.isEmpty
                                ? 'Profesional'
                                : providerName,
                            specialty:
                                specialty['name'] as String? ?? 'Servicio',
                            experienceYears:
                                widget.provider['experience_years'] as num? ??
                                0,
                            average: _viewModel.averageScore,
                            reviewCount: _viewModel.reviews.length,
                          ),
                          const SizedBox(height: 8),
                          _RatingDistribution(counts: _viewModel.scoreCounts),
                          const SizedBox(height: 18),
                          const Padding(
                            padding: EdgeInsets.only(left: 16),
                            child: Text(
                              'Opiniones recientes',
                              style: TextStyle(
                                fontSize: AppTypography.sectionTitle,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (_viewModel.reviews.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Este profesional aún no tiene opiniones.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          else
                            ..._viewModel.reviews.map(
                              (review) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _ReviewCard(review: review),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.isProviderView)
              ProviderBottomNavigationBar(
                profile: widget.profile,
                selected: RouteNames.providerProfile,
              )
            else
              ClientBottomNavigationBar(
                profile: widget.profile,
                selectedRoute: RouteNames.clientProviders,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProviderSummary extends StatelessWidget {
  const _ProviderSummary({
    required this.name,
    required this.specialty,
    required this.experienceYears,
    required this.average,
    required this.reviewCount,
  });

  final String name;
  final String specialty;
  final num experienceYears;
  final double average;
  final int reviewCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: _cardDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: AppTypography.sectionTitle,
            color: AppColors.primary,
          ),
        ),
        Text(
          '$specialty · ${experienceYears.toInt()} años de experiencia',
          style: const TextStyle(
            fontSize: AppTypography.label,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          reviewCount == 0 ? '— / 5' : '${_formatScore(average)} / 5',
          style: const TextStyle(
            fontSize: AppTypography.titleMedium,
            color: AppColors.primary,
          ),
        ),
        Row(
          children: [
            _StarRating(score: average, size: 15),
            const SizedBox(width: 5),
            Text(
              '·  $reviewCount opiniones',
              style: const TextStyle(color: AppColors.secondary),
            ),
          ],
        ),
      ],
    ),
  );
}

class _RatingDistribution extends StatelessWidget {
  const _RatingDistribution({required this.counts});

  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final totalRatings = counts.fold<int>(0, (sum, count) => sum + count);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Calificación general',
            style: TextStyle(
              fontSize: AppTypography.sectionTitle,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          ...List.generate(5, (index) {
            final stars = 5 - index;
            final count = counts[index];
            return SizedBox(
              height: 16,
              child: Row(
                children: [
                  Text(
                    '★' * stars + '☆' * (5 - stars),
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: AppTypography.captionEmphasis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: totalRatings == 0 ? 0 : count / totalRatings,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.secondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 26,
                    child: Text(
                      '$count',
                      style: const TextStyle(fontSize: AppTypography.caption),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Map<String, dynamic> review;

  Map<String, dynamic> get _author {
    final value = review['users'];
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
    final author = _author;
    final name = '${author['first_name'] ?? ''} ${author['last_name'] ?? ''}'
        .trim();
    final score = ((review['score'] as num?) ?? 0).toInt().clamp(0, 5);
    final comment = (review['comment'] as String?)?.trim();

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                name.isEmpty ? 'Cliente' : name,
                style: const TextStyle(
                  fontSize: AppTypography.label,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              const Text('·', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(width: 6),
              _StarRating(score: score.toDouble(), size: 14),
            ],
          ),
          if (comment != null && comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comment, style: const TextStyle(color: AppColors.textPrimary)),
          ],
          const SizedBox(height: 8),
          Text(
            _relativeDate(
              review['updated_at'] as String? ??
                  review['created_at'] as String?,
            ),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppTypography.label,
            ),
          ),
        ],
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.score, required this.size});

  final double score;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      final star = index + 1;
      final icon = score >= star
          ? Icons.star
          : score >= star - 0.75
          ? Icons.star_half
          : Icons.star_border;
      return Icon(icon, size: size, color: AppColors.secondary);
    }),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: AppColors.surface,
  border: Border.all(color: AppColors.border),
  borderRadius: BorderRadius.circular(13),
);

String _formatScore(double value) =>
    value.toStringAsFixed(1).replaceAll('.', ',');

String _relativeDate(String? value) {
  final date = value == null ? null : DateTime.tryParse(value)?.toLocal();
  if (date == null) return 'Fecha no disponible';
  final today = DateTime.now();
  final calendarDays = DateTime(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (calendarDays == 0) return 'Hoy';
  if (calendarDays == 1) return 'Hace 1 día';
  if (calendarDays < 0) return 'Hoy';
  if (calendarDays < 7) return 'Hace $calendarDays días';
  if (calendarDays < 30) {
    final weeks = (calendarDays / 7).floor();
    return weeks == 1 ? 'Hace 1 semana' : 'Hace $weeks semanas';
  }
  final months = (calendarDays / 30).floor();
  return months == 1 ? 'Hace 1 mes' : 'Hace $months meses';
}
