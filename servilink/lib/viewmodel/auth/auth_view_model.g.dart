// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AuthViewModel on _AuthViewModel, Store {
  late final _$isLoadingAtom = Atom(
    name: '_AuthViewModel.isLoading',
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
    name: '_AuthViewModel.errorMessage',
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

  late final _$infoMessageAtom = Atom(
    name: '_AuthViewModel.infoMessage',
    context: context,
  );

  @override
  String? get infoMessage {
    _$infoMessageAtom.reportRead();
    return super.infoMessage;
  }

  @override
  set infoMessage(String? value) {
    _$infoMessageAtom.reportWrite(value, super.infoMessage, () {
      super.infoMessage = value;
    });
  }

  late final _$signInAsyncAction = AsyncAction(
    '_AuthViewModel.signIn',
    context: context,
  );

  @override
  Future<ProfileModel?> signIn({
    required String email,
    required String password,
  }) {
    return _$signInAsyncAction.run(
      () => super.signIn(email: email, password: password),
    );
  }

  late final _$registerClientAsyncAction = AsyncAction(
    '_AuthViewModel.registerClient',
    context: context,
  );

  @override
  Future<ProfileModel?> registerClient({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) {
    return _$registerClientAsyncAction.run(
      () => super.registerClient(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      ),
    );
  }

  late final _$registerProviderAsyncAction = AsyncAction(
    '_AuthViewModel.registerProvider',
    context: context,
  );

  @override
  Future<ProfileModel?> registerProvider({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String specialtyId,
    required String description,
    required int experienceYears,
    String? phone,
  }) {
    return _$registerProviderAsyncAction.run(
      () => super.registerProvider(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        specialtyId: specialtyId,
        description: description,
        experienceYears: experienceYears,
        phone: phone,
      ),
    );
  }

  late final _$sendPasswordResetEmailAsyncAction = AsyncAction(
    '_AuthViewModel.sendPasswordResetEmail',
    context: context,
  );

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _$sendPasswordResetEmailAsyncAction.run(
      () => super.sendPasswordResetEmail(email),
    );
  }

  late final _$updatePasswordAsyncAction = AsyncAction(
    '_AuthViewModel.updatePassword',
    context: context,
  );

  @override
  Future<bool> updatePassword(String password) {
    return _$updatePasswordAsyncAction.run(
      () => super.updatePassword(password),
    );
  }

  late final _$loadSpecialtiesAsyncAction = AsyncAction(
    '_AuthViewModel.loadSpecialties',
    context: context,
  );

  @override
  Future<List<SpecialtyModel>> loadSpecialties() {
    return _$loadSpecialtiesAsyncAction.run(() => super.loadSpecialties());
  }

  @override
  String toString() {
    return '''
isLoading: ${isLoading},
errorMessage: ${errorMessage},
infoMessage: ${infoMessage}
    ''';
  }
}
