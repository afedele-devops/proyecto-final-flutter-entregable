import 'package:mobx/mobx.dart';

import 'package:servilink/core/repository/rating_repository.dart';

part 'provider_reviews_view_model.g.dart';

class ProviderReviewsViewModel = _ProviderReviewsViewModel
    with _$ProviderReviewsViewModel;

abstract class _ProviderReviewsViewModel with Store {
  _ProviderReviewsViewModel(this._ratingRepository);

  final RatingRepository _ratingRepository;

  @observable
  ObservableList<Map<String, dynamic>> reviews = ObservableList.of([]);

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  double get averageScore {
    final scores = reviews
        .map((review) => (review['score'] as num?)?.toDouble())
        .whereType<double>()
        .toList(growable: false);
    if (scores.isEmpty) return 0;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  @computed
  List<int> get scoreCounts => List<int>.generate(5, (index) {
    final score = 5 - index;
    return reviews.where((review) => review['score'] == score).length;
  }, growable: false);

  @action
  Future<void> loadReviews(String? providerId) async {
    isLoading = true;
    errorMessage = null;
    try {
      reviews
        ..clear()
        ..addAll(
          providerId == null || providerId.isEmpty
              ? const <Map<String, dynamic>>[]
              : await _ratingRepository.getProviderReviews(providerId),
        );
    } catch (_) {
      errorMessage = 'No se pudieron cargar las reseñas.';
    } finally {
      isLoading = false;
    }
  }
}
