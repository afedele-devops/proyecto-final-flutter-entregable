abstract interface class ProviderRepository {
  Future<List<Map<String, dynamic>>> getProviders();

  Future<List<Map<String, dynamic>>> getContractedProvidersForClient(
    String clientId, {
    int? limit = 3,
  });

  Future<String?> getProviderIdForUser(String userId);

  Future<Map<String, dynamic>?> getProviderProfileForUser(String userId);

  Future<void> updateProviderProfile({
    required String providerId,
    required String specialtyId,
    required String description,
    required int experienceYears,
  });
}
