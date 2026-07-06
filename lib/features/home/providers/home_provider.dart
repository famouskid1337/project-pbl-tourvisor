import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../shared/models/akomodasi_model.dart';
import '../../../shared/models/destinasi_model.dart';

class HomeState {
  final List<AkomodasiModel> youMightLike;
  final List<AkomodasiModel> highestRating;
  final List<DestinasiModel> destinations;
  final bool isLoading;
  final String? error;

  HomeState({
    this.youMightLike = const [],
    this.highestRating = const [],
    this.destinations = const [],
    this.isLoading = false,
    this.error,
  });

  HomeState copyWith({
    List<AkomodasiModel>? youMightLike,
    List<AkomodasiModel>? highestRating,
    List<DestinasiModel>? destinations,
    bool? isLoading,
    String? error,
  }) {
    return HomeState(
      youMightLike: youMightLike ?? this.youMightLike,
      highestRating: highestRating ?? this.highestRating,
      destinations: destinations ?? this.destinations,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final ApiService _api;

  HomeNotifier(this._api) : super(HomeState()) {
    fetchHome();
  }

  Future<void> fetchHome() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.get('/home');
      print('HOME RESPONSE: ${response.data}');
      final data = response.data['data'];

      state = state.copyWith(
        isLoading: false,
        youMightLike: (data['you_might_like'] as List)
            .map((e) => AkomodasiModel.fromJson(e))
            .toList(),
        highestRating: (data['highest_rating'] as List)
            .map((e) => AkomodasiModel.fromJson(e))
            .toList(),
        destinations: (data['destinations'] as List)
            .map((e) => DestinasiModel.fromJson(e))
            .toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ApiService());
});
