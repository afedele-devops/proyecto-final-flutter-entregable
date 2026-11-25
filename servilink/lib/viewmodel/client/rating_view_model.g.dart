// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$RatingViewModel on _RatingViewModel, Store {
  late final _$scoreAtom = Atom(
    name: '_RatingViewModel.score',
    context: context,
  );

  @override
  int get score {
    _$scoreAtom.reportRead();
    return super.score;
  }

  @override
  set score(int value) {
    _$scoreAtom.reportWrite(value, super.score, () {
      super.score = value;
    });
  }

  late final _$isSubmittingAtom = Atom(
    name: '_RatingViewModel.isSubmitting',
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
    name: '_RatingViewModel.errorMessage',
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

  late final _$isCheckingExistingRatingAtom = Atom(
    name: '_RatingViewModel.isCheckingExistingRating',
    context: context,
  );

  @override
  bool get isCheckingExistingRating {
    _$isCheckingExistingRatingAtom.reportRead();
    return super.isCheckingExistingRating;
  }

  @override
  set isCheckingExistingRating(bool value) {
    _$isCheckingExistingRatingAtom.reportWrite(
      value,
      super.isCheckingExistingRating,
      () {
        super.isCheckingExistingRating = value;
      },
    );
  }

  late final _$hasExistingRatingAtom = Atom(
    name: '_RatingViewModel.hasExistingRating',
    context: context,
  );

  @override
  bool get hasExistingRating {
    _$hasExistingRatingAtom.reportRead();
    return super.hasExistingRating;
  }

  @override
  set hasExistingRating(bool value) {
    _$hasExistingRatingAtom.reportWrite(value, super.hasExistingRating, () {
      super.hasExistingRating = value;
    });
  }

  late final _$loadErrorAtom = Atom(
    name: '_RatingViewModel.loadError',
    context: context,
  );

  @override
  String? get loadError {
    _$loadErrorAtom.reportRead();
    return super.loadError;
  }

  @override
  set loadError(String? value) {
    _$loadErrorAtom.reportWrite(value, super.loadError, () {
      super.loadError = value;
    });
  }

  late final _$existingCommentAtom = Atom(
    name: '_RatingViewModel.existingComment',
    context: context,
  );

  @override
  String get existingComment {
    _$existingCommentAtom.reportRead();
    return super.existingComment;
  }

  @override
  set existingComment(String value) {
    _$existingCommentAtom.reportWrite(value, super.existingComment, () {
      super.existingComment = value;
    });
  }

  late final _$loadExistingRatingAsyncAction = AsyncAction(
    '_RatingViewModel.loadExistingRating',
    context: context,
  );

  @override
  Future<void> loadExistingRating(String serviceOrderId) {
    return _$loadExistingRatingAsyncAction.run(
      () => super.loadExistingRating(serviceOrderId),
    );
  }

  late final _$submitAsyncAction = AsyncAction(
    '_RatingViewModel.submit',
    context: context,
  );

  @override
  Future<bool> submit({
    required String serviceOrderId,
    required String clientId,
    required String providerId,
    required String comment,
  }) {
    return _$submitAsyncAction.run(
      () => super.submit(
        serviceOrderId: serviceOrderId,
        clientId: clientId,
        providerId: providerId,
        comment: comment,
      ),
    );
  }

  late final _$_RatingViewModelActionController = ActionController(
    name: '_RatingViewModel',
    context: context,
  );

  @override
  void setScore(int value) {
    final _$actionInfo = _$_RatingViewModelActionController.startAction(
      name: '_RatingViewModel.setScore',
    );
    try {
      return super.setScore(value);
    } finally {
      _$_RatingViewModelActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
score: ${score},
isSubmitting: ${isSubmitting},
errorMessage: ${errorMessage},
isCheckingExistingRating: ${isCheckingExistingRating},
hasExistingRating: ${hasExistingRating},
loadError: ${loadError},
existingComment: ${existingComment}
    ''';
  }
}
