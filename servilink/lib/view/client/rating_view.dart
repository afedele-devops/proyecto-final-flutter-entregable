import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/client_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/viewmodel/client/rating_view_model.dart';

class RatingView extends StatefulWidget {
  const RatingView({super.key, required this.request, this.profile});
  final Map<String, dynamic> request;
  final ProfileModel? profile;

  @override
  State<RatingView> createState() => _RatingViewState();
}

class _RatingViewState extends State<RatingView> {
  final _commentController = TextEditingController();
  late final RatingViewModel _viewModel = getIt<RatingViewModel>();

  @override
  void initState() {
    super.initState();
    final requestId = widget.request['id'] as String?;
    if (requestId != null) _loadExistingRating(requestId);
  }

  Future<void> _loadExistingRating(String requestId) async {
    await _viewModel.loadExistingRating(requestId);
    if (mounted) _commentController.text = _viewModel.existingComment;
  }

  @override
  void dispose() {
    _commentController.dispose();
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

  Future<void> _submit() async {
    if (_viewModel.isCheckingExistingRating || _viewModel.loadError != null) {
      return;
    }
    if (_viewModel.hasExistingRating) {
      final shouldReplace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Reemplazar calificación?'),
          content: const Text(
            'Ya calificaste este servicio. Si continúas, la calificación '
            'anterior será reemplazada.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reemplazar'),
            ),
          ],
        ),
      );
      if (shouldReplace != true) return;
    }
    if (!mounted) return;

    final profile = widget.profile;
    final requestId = widget.request['id'] as String?;
    final providerId = widget.request['provider_id'] as String?;
    if (profile == null || requestId == null || providerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo identificar la solicitud.')),
      );
      return;
    }
    final success = await _viewModel.submit(
      serviceOrderId: requestId,
      clientId: profile.id,
      providerId: providerId,
      comment: _commentController.text,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.hasExistingRating
                ? 'Tu calificación fue actualizada.'
                : 'Gracias por compartir tu calificación.',
          ),
        ),
      );
      context.go(RouteNames.clientServiceOrders, extra: profile);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudo enviar la calificación.',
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
                        'Calificar servicio',
                        style: TextStyle(
                          fontSize: AppTypography.pageTitle,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '¿Cómo fue el servicio?',
                        style: TextStyle(
                          fontSize: AppTypography.titleSmall,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        margin: EdgeInsets.zero,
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
                                '${specialty['name'] ?? 'Servicio'} · ${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
                                    .trim(),
                                style: const TextStyle(
                                  fontSize: AppTypography.label,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Solicitud completada',
                                style: TextStyle(
                                  fontSize: AppTypography.label,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Observer(
                        builder: (_) => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            5,
                            (index) => IconButton(
                              visualDensity: VisualDensity.standard,
                              padding: const EdgeInsets.all(6),
                              constraints: const BoxConstraints.tightFor(
                                width: 52,
                                height: 52,
                              ),
                              onPressed: () => _viewModel.setScore(index + 1),
                              icon: Icon(
                                index < _viewModel.score
                                    ? Icons.star
                                    : Icons.star_border,
                                color: AppColors.secondary,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Observer(
                        builder: (_) => Center(
                          child: Text(
                            '${_viewModel.score} de 5',
                            style: const TextStyle(
                              fontSize: AppTypography.label,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      Observer(
                        builder: (_) {
                          if (_viewModel.isCheckingExistingRating) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: LinearProgressIndicator(),
                            );
                          }
                          final error = _viewModel.loadError;
                          if (error == null) {
                            if (!_viewModel.hasExistingRating) {
                              return const SizedBox.shrink();
                            }
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Ya calificaste este servicio. Puedes actualizar tu opinión.',
                                style: TextStyle(
                                  fontSize: AppTypography.label,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                error,
                                style: const TextStyle(color: AppColors.error),
                              ),
                              TextButton(
                                onPressed: () {
                                  final requestId =
                                      widget.request['id'] as String?;
                                  if (requestId != null) {
                                    _loadExistingRating(requestId);
                                  }
                                },
                                child: const Text('Reintentar'),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Comentario (opcional)',
                        style: TextStyle(
                          fontSize: AppTypography.label,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextField(
                        controller: _commentController,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 500,
                        style: const TextStyle(
                          fontSize: AppTypography.body,
                          color: AppColors.textPrimary,
                        ),
                        cursorColor: AppColors.brandBlue,
                        decoration: InputDecoration(
                          hintText: '',
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            borderSide: BorderSide(
                              color: AppColors.borderStrong,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            borderSide: BorderSide(
                              color: AppColors.brandBlue,
                              width: 1.5,
                            ),
                          ),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Observer(
                        builder: (_) => SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed:
                                _viewModel.isSubmitting ||
                                    _viewModel.isCheckingExistingRating ||
                                    _viewModel.loadError != null
                                ? null
                                : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              minimumSize: const Size.fromHeight(46),
                            ),
                            child: _viewModel.isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _viewModel.hasExistingRating
                                        ? 'Actualizar calificación'
                                        : 'Enviar calificación',
                                  ),
                          ),
                        ),
                      ),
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
