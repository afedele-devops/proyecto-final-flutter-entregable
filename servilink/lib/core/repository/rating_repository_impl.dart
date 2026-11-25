import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/repository/rating_repository.dart';

class RatingRepositoryImpl implements RatingRepository {
  RatingRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<Map<String, dynamic>?> getServiceOrderRating(
    String serviceOrderId,
  ) async {
    return await _client
        .from('ratings')
        .select('id, score, comment')
        .eq('service_order_id', serviceOrderId)
        .maybeSingle();
  }

  @override
  Future<List<Map<String, dynamic>>> getProviderReviews(
    String providerId,
  ) async {
    final rows = await _client
        .from('ratings')
        .select(
          'id, score, comment, created_at, updated_at, users!ratings_client_id_fkey(first_name, last_name)',
        )
        .eq('provider_id', providerId)
        .order('created_at', ascending: false);
    return rows;
  }

  @override
  Future<void> submitRating({
    required String serviceOrderId,
    required String clientId,
    required String providerId,
    required int score,
    String? comment,
  }) async {
    await _client.from('ratings').upsert({
      'service_order_id': serviceOrderId,
      'client_id': clientId,
      'provider_id': providerId,
      'score': score,
      'comment': comment?.trim().isEmpty ?? true ? null : comment!.trim(),
    }, onConflict: 'service_order_id');
  }
}
