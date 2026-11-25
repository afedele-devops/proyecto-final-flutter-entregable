import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/repository/provider_repository.dart';

class ProviderRepositoryImpl implements ProviderRepository {
  ProviderRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> getProviders() async {
    final rows = await _client
        .from('providers')
        .select(
          'id, user_id, specialty_id, description, experience_years, users!inner(first_name, last_name), specialties!inner(name), ratings(score)',
        )
        .order('experience_years', ascending: false);
    return rows;
  }

  @override
  Future<List<Map<String, dynamic>>> getContractedProvidersForClient(
    String clientId, {
    int? limit = 3,
  }) async {
    final orders = await _client
        .from('service_orders')
        .select('provider_id, created_at')
        .eq('client_id', clientId)
        .order('created_at', ascending: false);
    final providerIds = orders
        .map((row) => row['provider_id'] as String?)
        .whereType<String>()
        .toSet()
        .toList(growable: false);
    if (providerIds.isEmpty) return const [];

    final rows = await _client
        .from('providers')
        .select(
          'id, specialty_id, description, experience_years, users!inner(first_name, last_name), specialties!inner(name), ratings(score)',
        )
        .inFilter('id', providerIds);
    final providersById = {for (final row in rows) row['id'] as String: row};
    return providerIds
        .map((id) => providersById[id])
        .whereType<Map<String, dynamic>>()
        .take(limit ?? providerIds.length)
        .toList(growable: false);
  }

  @override
  Future<String?> getProviderIdForUser(String userId) async {
    final row = await _client
        .from('providers')
        .select('id')
        .eq('user_id', userId)
        .maybeSingle();
    return row?['id'] as String?;
  }

  @override
  Future<Map<String, dynamic>?> getProviderProfileForUser(String userId) async {
    final row = await _client
        .from('providers')
        .select(
          'id, specialty_id, description, experience_years, specialties(name), ratings(score)',
        )
        .eq('user_id', userId)
        .maybeSingle();
    return row;
  }

  @override
  Future<void> updateProviderProfile({
    required String providerId,
    required String specialtyId,
    required String description,
    required int experienceYears,
  }) async {
    await _client
        .from('providers')
        .update({
          'description': description.trim(),
          'specialty_id': specialtyId,
          'experience_years': experienceYears,
        })
        .eq('id', providerId);
  }
}
