import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/review_model.dart';

class DetailReviewsState {
  final bool isLoading;
  final List<ReviewModel> reviews;
  final String? error;

  const DetailReviewsState({
    this.isLoading = false,
    this.reviews = const [],
    this.error,
  });

  DetailReviewsState copyWith({
    bool? isLoading,
    List<ReviewModel>? reviews,
    String? error,
  }) {
    return DetailReviewsState(
      isLoading: isLoading ?? this.isLoading,
      reviews: reviews ?? this.reviews,
      error: error ?? this.error,
    );
  }
}

class DetailReviewsNotifier extends StateNotifier<DetailReviewsState> {
  final String slug;
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  DetailReviewsNotifier(this.slug) : super(const DetailReviewsState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _dio.get('/accommodations/$slug/reviews');
      final reviews = (response.data['data'] as List)
          .map((e) => ReviewModel.fromJson(e))
          .toList();
      state = state.copyWith(isLoading: false, reviews: reviews);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final detailReviewsProvider = StateNotifierProvider.family
    <DetailReviewsNotifier, DetailReviewsState, String>(
  (ref, slug) => DetailReviewsNotifier(slug),
);