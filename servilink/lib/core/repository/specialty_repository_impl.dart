import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/repository/specialty_repository.dart';

class SpecialtyRepositoryImpl implements SpecialtyRepository {
  SpecialtyRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<SpecialtyModel>> getSpecialties() async {
    final rows = await _client
        .from('specialties')
        .select('id, name, description')
        .order('name');

    return rows
        .map((row) => SpecialtyModel.fromJson(row))
        .toList(growable: false);
  }

  @override
  Future<List<SpecialtyModel>> getContractedSpecialtiesForClient(
    String clientId,
  ) async {
    final rows = await _client
        .from('service_orders')
        .select('specialties(id, name, description)')
        .eq('client_id', clientId)
        .order('created_at', ascending: false);
    final byId = <String, SpecialtyModel>{};
    for (final row in rows) {
      final relation = row['specialties'];
      final specialty = relation is Map<String, dynamic>
          ? relation
          : relation is List &&
                relation.isNotEmpty &&
                relation.first is Map<String, dynamic>
          ? relation.first as Map<String, dynamic>
          : null;
      if (specialty == null) continue;
      final model = SpecialtyModel.fromJson(specialty);
      byId.putIfAbsent(model.id, () => model);
    }
    return byId.values.toList(growable: false);
  }
}
