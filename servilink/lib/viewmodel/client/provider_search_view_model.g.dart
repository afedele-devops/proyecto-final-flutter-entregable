// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_search_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ProviderSearchViewModel on _ProviderSearchViewModel, Store {
  Computed<List<String>>? _$specialtiesComputed;

  @override
  List<String> get specialties =>
      (_$specialtiesComputed ??= Computed<List<String>>(
        () => super.specialties,
        name: '_ProviderSearchViewModel.specialties',
      )).value;
  Computed<List<Map<String, dynamic>>>? _$filteredProvidersComputed;

  @override
  List<Map<String, dynamic>> get filteredProviders =>
      (_$filteredProvidersComputed ??= Computed<List<Map<String, dynamic>>>(
        () => super.filteredProviders,
        name: '_ProviderSearchViewModel.filteredProviders',
      )).value;

  late final _$providersAtom = Atom(
    name: '_ProviderSearchViewModel.providers',
    context: context,
  );

  @override
  ObservableList<Map<String, dynamic>> get providers {
    _$providersAtom.reportRead();
    return super.providers;
  }

  @override
  set providers(ObservableList<Map<String, dynamic>> value) {
    _$providersAtom.reportWrite(value, super.providers, () {
      super.providers = value;
    });
  }

  late final _$searchQueryAtom = Atom(
    name: '_ProviderSearchViewModel.searchQuery',
    context: context,
  );

  @override
  String get searchQuery {
    _$searchQueryAtom.reportRead();
    return super.searchQuery;
  }

  @override
  set searchQuery(String value) {
    _$searchQueryAtom.reportWrite(value, super.searchQuery, () {
      super.searchQuery = value;
    });
  }

  late final _$selectedSpecialtyAtom = Atom(
    name: '_ProviderSearchViewModel.selectedSpecialty',
    context: context,
  );

  @override
  String? get selectedSpecialty {
    _$selectedSpecialtyAtom.reportRead();
    return super.selectedSpecialty;
  }

  @override
  set selectedSpecialty(String? value) {
    _$selectedSpecialtyAtom.reportWrite(value, super.selectedSpecialty, () {
      super.selectedSpecialty = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_ProviderSearchViewModel.isLoading',
    context: context,
  );

  @override
  bool get isLoading {
    _$isLoadingAtom.reportRead();
    return super.isLoading;
  }

  @override
  set isLoading(bool value) {
    _$isLoadingAtom.reportWrite(value, super.isLoading, () {
      super.isLoading = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_ProviderSearchViewModel.errorMessage',
    context: context,
  );

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$loadProvidersAsyncAction = AsyncAction(
    '_ProviderSearchViewModel.loadProviders',
    context: context,
  );

  @override
  Future<void> loadProviders() {
    return _$loadProvidersAsyncAction.run(() => super.loadProviders());
  }

  late final _$_ProviderSearchViewModelActionController = ActionController(
    name: '_ProviderSearchViewModel',
    context: context,
  );

  @override
  void updateSearch(String value) {
    final _$actionInfo = _$_ProviderSearchViewModelActionController.startAction(
      name: '_ProviderSearchViewModel.updateSearch',
    );
    try {
      return super.updateSearch(value);
    } finally {
      _$_ProviderSearchViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  void selectSpecialty(String? value) {
    final _$actionInfo = _$_ProviderSearchViewModelActionController.startAction(
      name: '_ProviderSearchViewModel.selectSpecialty',
    );
    try {
      return super.selectSpecialty(value);
    } finally {
      _$_ProviderSearchViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
providers: ${providers},
searchQuery: ${searchQuery},
selectedSpecialty: ${selectedSpecialty},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
specialties: ${specialties},
filteredProviders: ${filteredProviders}
    ''';
  }
}
