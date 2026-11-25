// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_home_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ProviderHomeViewModel on _ProviderHomeViewModel, Store {
  Computed<List<Map<String, dynamic>>>? _$pendingOrdersComputed;

  @override
  List<Map<String, dynamic>> get pendingOrders =>
      (_$pendingOrdersComputed ??= Computed<List<Map<String, dynamic>>>(
        () => super.pendingOrders,
        name: '_ProviderHomeViewModel.pendingOrders',
      )).value;
  Computed<List<Map<String, dynamic>>>? _$activeOrdersComputed;

  @override
  List<Map<String, dynamic>> get activeOrders =>
      (_$activeOrdersComputed ??= Computed<List<Map<String, dynamic>>>(
        () => super.activeOrders,
        name: '_ProviderHomeViewModel.activeOrders',
      )).value;
  Computed<int>? _$pendingCountComputed;

  @override
  int get pendingCount => (_$pendingCountComputed ??= Computed<int>(
    () => super.pendingCount,
    name: '_ProviderHomeViewModel.pendingCount',
  )).value;
  Computed<int>? _$activeCountComputed;

  @override
  int get activeCount => (_$activeCountComputed ??= Computed<int>(
    () => super.activeCount,
    name: '_ProviderHomeViewModel.activeCount',
  )).value;

  late final _$ordersAtom = Atom(
    name: '_ProviderHomeViewModel.orders',
    context: context,
  );

  @override
  ObservableList<Map<String, dynamic>> get orders {
    _$ordersAtom.reportRead();
    return super.orders;
  }

  @override
  set orders(ObservableList<Map<String, dynamic>> value) {
    _$ordersAtom.reportWrite(value, super.orders, () {
      super.orders = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_ProviderHomeViewModel.isLoading',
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
    name: '_ProviderHomeViewModel.errorMessage',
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

  late final _$loadDashboardAsyncAction = AsyncAction(
    '_ProviderHomeViewModel.loadDashboard',
    context: context,
  );

  @override
  Future<void> loadDashboard(String? userId) {
    return _$loadDashboardAsyncAction.run(() => super.loadDashboard(userId));
  }

  @override
  String toString() {
    return '''
orders: ${orders},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
pendingOrders: ${pendingOrders},
activeOrders: ${activeOrders},
pendingCount: ${pendingCount},
activeCount: ${activeCount}
    ''';
  }
}
