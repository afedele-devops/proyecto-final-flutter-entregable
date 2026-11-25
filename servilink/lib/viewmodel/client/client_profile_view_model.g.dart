// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_profile_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ClientProfileViewModel on _ClientProfileViewModel, Store {
  late final _$isSavingAtom = Atom(
    name: '_ClientProfileViewModel.isSaving',
    context: context,
  );

  @override
  bool get isSaving {
    _$isSavingAtom.reportRead();
    return super.isSaving;
  }

  @override
  set isSaving(bool value) {
    _$isSavingAtom.reportWrite(value, super.isSaving, () {
      super.isSaving = value;
    });
  }

  late final _$isSigningOutAtom = Atom(
    name: '_ClientProfileViewModel.isSigningOut',
    context: context,
  );

  @override
  bool get isSigningOut {
    _$isSigningOutAtom.reportRead();
    return super.isSigningOut;
  }

  @override
  set isSigningOut(bool value) {
    _$isSigningOutAtom.reportWrite(value, super.isSigningOut, () {
      super.isSigningOut = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_ClientProfileViewModel.errorMessage',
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

  late final _$saveAsyncAction = AsyncAction(
    '_ClientProfileViewModel.save',
    context: context,
  );

  @override
  Future<bool> save({
    required String id,
    required String firstName,
    required String lastName,
    required String phone,
  }) {
    return _$saveAsyncAction.run(
      () => super.save(
        id: id,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      ),
    );
  }

  late final _$signOutAsyncAction = AsyncAction(
    '_ClientProfileViewModel.signOut',
    context: context,
  );

  @override
  Future<bool> signOut() {
    return _$signOutAsyncAction.run(() => super.signOut());
  }

  @override
  String toString() {
    return '''
isSaving: ${isSaving},
isSigningOut: ${isSigningOut},
errorMessage: ${errorMessage}
    ''';
  }
}
