import 'package:servilink/core/model/specialty_model.dart';

abstract interface class SpecialtyRepository {
  Future<List<SpecialtyModel>> getSpecialties();

  Future<List<SpecialtyModel>> getContractedSpecialtiesForClient(
    String clientId,
  );
}
