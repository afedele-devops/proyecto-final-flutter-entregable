// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_service_orders_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ClientServiceOrdersViewModel on _ClientServiceOrdersViewModel, Store {
  Computed<List<Map<String, dynamic>>>? _$filteredRequestsComputed;

  @override
  List<Map<String, dynamic>> get filteredRequests =>
      (_$filteredRequestsComputed ??= Computed<List<Map<String, dynamic>>>(
        () => super.filteredRequests,
        name: '_ClientServiceOrdersViewModel.filteredRequests',
      )).value;

  late final _$requestsAtom = Atom(
    name: '_ClientServiceOrdersViewModel.requests',
    context: context,
  );

  @override
  ObservableList<Map<String, dynamic>> get requests {
    _$requestsAtom.reportRead();
    return super.requests;
  }

  @override
  set requests(ObservableList<Map<String, dynamic>> value) {
    _$requestsAtom.reportWrite(value, super.requests, () {
      super.requests = value;
    });
  }

  late final _$statusFilterAtom = Atom(
    name: '_ClientServiceOrdersViewModel.statusFilter',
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

  late final _$isLoadingAtom = Atom(
    name: '_ClientServiceOrdersViewModel.isLoading',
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
    name: '_ClientServiceOrdersViewModel.isSubmitting',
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
    name: '_ClientServiceOrdersViewModel.errorMessage',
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

  late final _$loadClientRequestsAsyncAction = AsyncAction(
    '_ClientServiceOrdersViewModel.loadClientRequests',
    context: context,
  );

  @override
  Future<void> loadClientRequests(String? clientId) {
    return _$loadClientRequestsAsyncAction.run(
      () => super.loadClientRequests(clientId),
    );
  }

  late final _$createRequestAsyncAction = AsyncAction(
    '_ClientServiceOrdersViewModel.createRequest',
    context: context,
  );

  @override
  Future<bool> createRequest({
    required String clientId,
    required String providerId,
    required String specialtyId,
    required String description,
    required String address,
  }) {
    return _$createRequestAsyncAction.run(
      () => super.createRequest(
        clientId: clientId,
        providerId: providerId,
        specialtyId: specialtyId,
        description: description,
        address: address,
      ),
    );
  }

  late final _$cancelRequestAsyncAction = AsyncAction(
    '_ClientServiceOrdersViewModel.cancelRequest',
    context: context,
  );

  @override
  Future<bool> cancelRequest(String requestId) {
    return _$cancelRequestAsyncAction.run(() => super.cancelRequest(requestId));
  }

  late final _$_ClientServiceOrdersViewModelActionController = ActionController(
    name: '_ClientServiceOrdersViewModel',
    context: context,
  );

  @override
  void selectStatusFilter(String value) {
    final _$actionInfo = _$_ClientServiceOrdersViewModelActionController
        .startAction(name: '_ClientServiceOrdersViewModel.selectStatusFilter');
    try {
      return super.selectStatusFilter(value);
    } finally {
      _$_ClientServiceOrdersViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
requests: ${requests},
statusFilter: ${statusFilter},
isLoading: ${isLoading},
isSubmitting: ${isSubmitting},
errorMessage: ${errorMessage},
filteredRequests: ${filteredRequests}
    ''';
  }
}
