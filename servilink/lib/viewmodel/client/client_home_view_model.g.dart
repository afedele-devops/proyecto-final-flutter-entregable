// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_home_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ClientHomeViewModel on _ClientHomeViewModel, Store {
  late final _$specialtiesAtom = Atom(
    name: '_ClientHomeViewModel.specialties',
    context: context,
  );

  @override
  ObservableList<SpecialtyModel> get specialties {
    _$specialtiesAtom.reportRead();
    return super.specialties;
  }

  @override
  set specialties(ObservableList<SpecialtyModel> value) {
    _$specialtiesAtom.reportWrite(value, super.specialties, () {
      super.specialties = value;
    });
  }

  late final _$featuredProvidersAtom = Atom(
    name: '_ClientHomeViewModel.featuredProviders',
    context: context,
  );

  @override
  ObservableList<Map<String, dynamic>> get featuredProviders {
    _$featuredProvidersAtom.reportRead();
    return super.featuredProviders;
  }

  @override
  set featuredProviders(ObservableList<Map<String, dynamic>> value) {
    _$featuredProvidersAtom.reportWrite(value, super.featuredProviders, () {
      super.featuredProviders = value;
    });
  }

  late final _$recentOrdersAtom = Atom(
    name: '_ClientHomeViewModel.recentOrders',
    context: context,
  );

  @override
  ObservableList<Map<String, dynamic>> get recentOrders {
    _$recentOrdersAtom.reportRead();
    return super.recentOrders;
  }

  @override
  set recentOrders(ObservableList<Map<String, dynamic>> value) {
    _$recentOrdersAtom.reportWrite(value, super.recentOrders, () {
      super.recentOrders = value;
    });
  }

  late final _$loadingSpecialtiesAtom = Atom(
    name: '_ClientHomeViewModel.loadingSpecialties',
    context: context,
  );

  @override
  bool get loadingSpecialties {
    _$loadingSpecialtiesAtom.reportRead();
    return super.loadingSpecialties;
  }

  @override
  set loadingSpecialties(bool value) {
    _$loadingSpecialtiesAtom.reportWrite(value, super.loadingSpecialties, () {
      super.loadingSpecialties = value;
    });
  }

  late final _$loadingProvidersAtom = Atom(
    name: '_ClientHomeViewModel.loadingProviders',
    context: context,
  );

  @override
  bool get loadingProviders {
    _$loadingProvidersAtom.reportRead();
    return super.loadingProviders;
  }

  @override
  set loadingProviders(bool value) {
    _$loadingProvidersAtom.reportWrite(value, super.loadingProviders, () {
      super.loadingProviders = value;
    });
  }

  late final _$loadingOrdersAtom = Atom(
    name: '_ClientHomeViewModel.loadingOrders',
    context: context,
  );

  @override
  bool get loadingOrders {
    _$loadingOrdersAtom.reportRead();
    return super.loadingOrders;
  }

  @override
  set loadingOrders(bool value) {
    _$loadingOrdersAtom.reportWrite(value, super.loadingOrders, () {
      super.loadingOrders = value;
    });
  }

  late final _$specialtiesErrorAtom = Atom(
    name: '_ClientHomeViewModel.specialtiesError',
    context: context,
  );

  @override
  String? get specialtiesError {
    _$specialtiesErrorAtom.reportRead();
    return super.specialtiesError;
  }

  @override
  set specialtiesError(String? value) {
    _$specialtiesErrorAtom.reportWrite(value, super.specialtiesError, () {
      super.specialtiesError = value;
    });
  }

  late final _$providersErrorAtom = Atom(
    name: '_ClientHomeViewModel.providersError',
    context: context,
  );

  @override
  String? get providersError {
    _$providersErrorAtom.reportRead();
    return super.providersError;
  }

  @override
  set providersError(String? value) {
    _$providersErrorAtom.reportWrite(value, super.providersError, () {
      super.providersError = value;
    });
  }

  late final _$ordersErrorAtom = Atom(
    name: '_ClientHomeViewModel.ordersError',
    context: context,
  );

  @override
  String? get ordersError {
    _$ordersErrorAtom.reportRead();
    return super.ordersError;
  }

  @override
  set ordersError(String? value) {
    _$ordersErrorAtom.reportWrite(value, super.ordersError, () {
      super.ordersError = value;
    });
  }

  late final _$loadSpecialtiesAsyncAction = AsyncAction(
    '_ClientHomeViewModel.loadSpecialties',
    context: context,
  );

  @override
  Future<void> loadSpecialties(String? clientId) {
    return _$loadSpecialtiesAsyncAction.run(
      () => super.loadSpecialties(clientId),
    );
  }

  late final _$loadFeaturedProvidersAsyncAction = AsyncAction(
    '_ClientHomeViewModel.loadFeaturedProviders',
    context: context,
  );

  @override
  Future<void> loadFeaturedProviders(String? clientId) {
    return _$loadFeaturedProvidersAsyncAction.run(
      () => super.loadFeaturedProviders(clientId),
    );
  }

  late final _$loadRecentOrdersAsyncAction = AsyncAction(
    '_ClientHomeViewModel.loadRecentOrders',
    context: context,
  );

  @override
  Future<void> loadRecentOrders(String? clientId) {
    return _$loadRecentOrdersAsyncAction.run(
      () => super.loadRecentOrders(clientId),
    );
  }

  late final _$_ClientHomeViewModelActionController = ActionController(
    name: '_ClientHomeViewModel',
    context: context,
  );

  @override
  Future<void> retrySpecialties(String? clientId) {
    final _$actionInfo = _$_ClientHomeViewModelActionController.startAction(
      name: '_ClientHomeViewModel.retrySpecialties',
    );
    try {
      return super.retrySpecialties(clientId);
    } finally {
      _$_ClientHomeViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  Future<void> retryProviders(String? clientId) {
    final _$actionInfo = _$_ClientHomeViewModelActionController.startAction(
      name: '_ClientHomeViewModel.retryProviders',
    );
    try {
      return super.retryProviders(clientId);
    } finally {
      _$_ClientHomeViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  Future<void> retryOrders(String? clientId) {
    final _$actionInfo = _$_ClientHomeViewModelActionController.startAction(
      name: '_ClientHomeViewModel.retryOrders',
    );
    try {
      return super.retryOrders(clientId);
    } finally {
      _$_ClientHomeViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
specialties: ${specialties},
featuredProviders: ${featuredProviders},
recentOrders: ${recentOrders},
loadingSpecialties: ${loadingSpecialties},
loadingProviders: ${loadingProviders},
loadingOrders: ${loadingOrders},
specialtiesError: ${specialtiesError},
providersError: ${providersError},
ordersError: ${ordersError}
    ''';
  }
}
