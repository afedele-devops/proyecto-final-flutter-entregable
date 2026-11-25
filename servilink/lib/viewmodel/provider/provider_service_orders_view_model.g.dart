// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_service_orders_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ProviderServiceOrdersViewModel
    on _ProviderServiceOrdersViewModel, Store {
  late final _$ordersAtom = Atom(
    name: '_ProviderServiceOrdersViewModel.orders',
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
    name: '_ProviderServiceOrdersViewModel.isLoading',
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

  late final _$isSubmittingAtom = Atom(
    name: '_ProviderServiceOrdersViewModel.isSubmitting',
    context: context,
  );

  @override
  bool get isSubmitting {
    _$isSubmittingAtom.reportRead();
    return super.isSubmitting;
  }

  @override
  set isSubmitting(bool value) {
    _$isSubmittingAtom.reportWrite(value, super.isSubmitting, () {
      super.isSubmitting = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_ProviderServiceOrdersViewModel.errorMessage',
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

  late final _$statusFilterAtom = Atom(
    name: '_ProviderServiceOrdersViewModel.statusFilter',
    context: context,
  );

  @override
  String get statusFilter {
    _$statusFilterAtom.reportRead();
    return super.statusFilter;
  }

  @override
  set statusFilter(String value) {
    _$statusFilterAtom.reportWrite(value, super.statusFilter, () {
      super.statusFilter = value;
    });
  }

  late final _$currentStatusAtom = Atom(
    name: '_ProviderServiceOrdersViewModel.currentStatus',
    context: context,
  );

  @override
  String get currentStatus {
    _$currentStatusAtom.reportRead();
    return super.currentStatus;
  }

  @override
  set currentStatus(String value) {
    _$currentStatusAtom.reportWrite(value, super.currentStatus, () {
      super.currentStatus = value;
    });
  }

  late final _$loadDashboardAsyncAction = AsyncAction(
    '_ProviderServiceOrdersViewModel.loadDashboard',
    context: context,
  );

  @override
  Future<void> loadDashboard(String? userId) {
    return _$loadDashboardAsyncAction.run(() => super.loadDashboard(userId));
  }

  late final _$loadProviderOrdersAsyncAction = AsyncAction(
    '_ProviderServiceOrdersViewModel.loadProviderOrders',
    context: context,
  );

  @override
  Future<void> loadProviderOrders(String? userId, {String? status}) {
    return _$loadProviderOrdersAsyncAction.run(
      () => super.loadProviderOrders(userId, status: status),
    );
  }

  late final _$changeStatusAsyncAction = AsyncAction(
    '_ProviderServiceOrdersViewModel.changeStatus',
    context: context,
  );

  @override
  Future<bool> changeStatus({
    required String serviceOrderId,
    required ServiceOrderStatus status,
  }) {
    return _$changeStatusAsyncAction.run(
      () => super.changeStatus(serviceOrderId: serviceOrderId, status: status),
    );
  }

  late final _$_ProviderServiceOrdersViewModelActionController =
      ActionController(
        name: '_ProviderServiceOrdersViewModel',
        context: context,
      );

  @override
  void initializeRequestStatus(String status) {
    final _$actionInfo = _$_ProviderServiceOrdersViewModelActionController
        .startAction(
          name: '_ProviderServiceOrdersViewModel.initializeRequestStatus',
        );
    try {
      return super.initializeRequestStatus(status);
    } finally {
      _$_ProviderServiceOrdersViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
orders: ${orders},
isLoading: ${isLoading},
isSubmitting: ${isSubmitting},
errorMessage: ${errorMessage},
statusFilter: ${statusFilter},
currentStatus: ${currentStatus}
    ''';
  }
}
