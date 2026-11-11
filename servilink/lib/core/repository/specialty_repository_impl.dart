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
}
