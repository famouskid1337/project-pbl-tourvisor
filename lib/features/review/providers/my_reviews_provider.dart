import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/review_model.dart';
import '../../../shared/services/auth_service.dart';

class MyReviewsState {
  final bool isLoading;
  final List<ReviewModel> reviews;
  final String? error;

  const MyReviewsState({
    this.isLoading = false,
    this.reviews = const [],
    this.error,
  });

  MyReviewsState copyWith({
    bool? isLoading,
    List<ReviewModel>? reviews,
    String? error,
  }) {
    return MyReviewsState(
      isLoading: isLoading ?? this.isLoading,
      reviews: reviews ?? this.reviews,
      error: error ?? this.error,
    );
  }
}

class MyReviewsNotifier extends StateNotifier<MyReviewsState> {
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  MyReviewsNotifier() : super(const MyReviewsState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final token = await AuthService.getToken();
      final response = await _dio.get(
        '/reviews/mine',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final reviews = (response.data['data'] as List)
          .map((e) => ReviewModel.fromJson(e))
          .toList();
      state = state.copyWith(isLoading: false, reviews: reviews);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> delete(int reviewId) async {
    try {
      final token = await AuthService.getToken();
      await _dio.delete(
        '/reviews/$reviewId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      state = state.copyWith(
        reviews: state.reviews.where((r) => r.id != reviewId).toList(),
      );
    } catch (e) {
      // handle error
    }
  }
}

final myReviewsProvider =
    StateNotifierProvider<MyReviewsNotifier, MyReviewsState>(
      (ref) => MyReviewsNotifier(),
    );
