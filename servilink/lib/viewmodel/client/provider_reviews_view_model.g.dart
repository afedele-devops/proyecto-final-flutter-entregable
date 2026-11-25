// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_reviews_view_model.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ProviderReviewsViewModel on _ProviderReviewsViewModel, Store {
  Computed<double>? _$averageScoreComputed;

  @override
  double get averageScore => (_$averageScoreComputed ??= Computed<double>(
    () => super.averageScore,
    name: '_ProviderReviewsViewModel.averageScore',
  )).value;
  Computed<List<int>>? _$scoreCountsComputed;

  @override
  List<int> get scoreCounts => (_$scoreCountsComputed ??= Computed<List<int>>(
    () => super.scoreCounts,
    name: '_ProviderReviewsViewModel.scoreCounts',
  )).value;

  late final _$reviewsAtom = Atom(
    name: '_ProviderReviewsViewModel.reviews',
    context: context,
  );

  @override
  ObservableList<Map<String, dynamic>> get reviews {
    _$reviewsAtom.reportRead();
    return super.reviews;
  }

  @override
  set reviews(ObservableList<Map<String, dynamic>> value) {
    _$reviewsAtom.reportWrite(value, super.reviews, () {
      super.reviews = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_ProviderReviewsViewModel.isLoading',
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
    name: '_ProviderReviewsViewModel.errorMessage',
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

  late final _$loadReviewsAsyncAction = AsyncAction(
    '_ProviderReviewsViewModel.loadReviews',
    context: context,
  );

  @override
  Future<void> loadReviews(String? providerId) {
    return _$loadReviewsAsyncAction.run(() => super.loadReviews(providerId));
  }

  @override
  String toString() {
    return '''
reviews: ${reviews},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
averageScore: ${averageScore},
scoreCounts: ${scoreCounts}
    ''';
  }
}
