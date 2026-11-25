import 'package:mobx/mobx.dart';

import 'package:servilink/core/repository/provider_repository.dart';

part 'provider_search_view_model.g.dart';

class ProviderSearchViewModel = _ProviderSearchViewModel
    with _$ProviderSearchViewModel;

abstract class _ProviderSearchViewModel with Store {
  _ProviderSearchViewModel(this._providerRepository);

  final ProviderRepository _providerRepository;

  @observable
  ObservableList<Map<String, dynamic>> providers = ObservableList.of([]);

  @observable
  String searchQuery = '';

  @observable
  String? selectedSpecialty;

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  List<String> get specialties {
    final names =
        providers
            .map((row) => _relation(row['specialties'])['name'])
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    return names;
  }

  @computed
  List<Map<String, dynamic>> get filteredProviders {
    final query = searchQuery.trim().toLowerCase();
    return providers
        .where((row) {
          final user = _relation(row['users']);
          final name = '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'
              .toLowerCase();
          final specialty =
              _relation(row['specialties'])['name'] as String? ?? '';
          return name.contains(query) &&
              (selectedSpecialty == null || specialty == selectedSpecialty);
        })
        .toList(growable: false);
  }

  @action
  Future<void> loadProviders() async {
    isLoading = true;
    errorMessage = null;
    try {
      providers
        ..clear()
        ..addAll(await _providerRepository.getProviders());
    } catch (_) {
      errorMessage = 'No se pudieron cargar los profesionales.';
    } finally {
      isLoading = false;
    }
  }

  @action
  void updateSearch(String value) => searchQuery = value;

  @action
  void selectSpecialty(String? value) => selectedSpecialty = value;
}

Map<String, dynamic> _relation(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is List &&
      value.isNotEmpty &&
      value.first is Map<String, dynamic>) {
    return value.first as Map<String, dynamic>;
  }
  return const {};
}
