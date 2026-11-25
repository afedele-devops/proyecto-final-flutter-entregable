abstract interface class RatingRepository {
  Future<Map<String, dynamic>?> getServiceOrderRating(String serviceOrderId);

  Future<List<Map<String, dynamic>>> getProviderReviews(String providerId);

  Future<void> submitRating({
    required String serviceOrderId,
    required String clientId,
    required String providerId,
    required int score,
    String? comment,
  });
}
