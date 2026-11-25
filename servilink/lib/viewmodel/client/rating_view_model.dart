import 'package:mobx/mobx.dart';

import 'package:servilink/core/repository/rating_repository.dart';

part 'rating_view_model.g.dart';

class RatingViewModel = _RatingViewModel with _$RatingViewModel;

abstract class _RatingViewModel with Store {
  _RatingViewModel(this._ratingRepository);

  final RatingRepository _ratingRepository;

  @observable
  int score = 4;

  @observable
  bool isSubmitting = false;

  @observable
  String? errorMessage;

  @observable
  bool isCheckingExistingRating = true;

  @observable
  bool hasExistingRating = false;

  @observable
  String? loadError;

  @observable
  String existingComment = '';

  @action
  void setScore(int value) => score = value.clamp(1, 5);

  @action
  Future<void> loadExistingRating(String serviceOrderId) async {
    isCheckingExistingRating = true;
    loadError = null;
    try {
      final rating = await _ratingRepository.getServiceOrderRating(
        serviceOrderId,
      );
      hasExistingRating = rating != null;
      if (rating == null) {
        score = 4;
        existingComment = '';
      } else {
        score = ((rating['score'] as num?) ?? 4).toInt().clamp(1, 5);
        existingComment = rating['comment'] as String? ?? '';
      }
    } catch (_) {
      loadError = 'No se pudo verificar si ya calificaste este servicio.';
    } finally {
      isCheckingExistingRating = false;
    }
  }

  @action
  Future<bool> submit({
    required String serviceOrderId,
    required String clientId,
    required String providerId,
    required String comment,
  }) async {
    isSubmitting = true;
    errorMessage = null;
    try {
      await _ratingRepository.submitRating(
        serviceOrderId: serviceOrderId,
        clientId: clientId,
        providerId: providerId,
        score: score,
        comment: comment,
      );
      return true;
    } catch (_) {
      errorMessage = 'No se pudo enviar la calificación.';
      return false;
    } finally {
      isSubmitting = false;
    }
  }
}
