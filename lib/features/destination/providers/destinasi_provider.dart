import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../shared/models/destinasi_model.dart';

class DestinasiListState {
  final List<DestinasiModel> destinations;
  final bool isLoading;
  final String? error;

  DestinasiListState({
    this.destinations = const [],
    this.isLoading = false,
    this.error,
  });

  DestinasiListState copyWith({
    List<DestinasiModel>? destinations,
    bool? isLoading,
    String? error,
  }) {
    return DestinasiListState(
      destinations: destinations ?? this.destinations,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DestinasiListNotifier extends StateNotifier<DestinasiListState> {
  final ApiService _api;

  DestinasiListNotifier(this._api) : super(DestinasiListState()) {
    fetchDestinations();
  }

  Future<void> fetchDestinations() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.get('/destinations');
      final data = response.data['data'] as List;

      state = state.copyWith(
        isLoading: false,
        destinations: data.map((e) => DestinasiModel.fromJson(e)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final destinasiListProvider =
    StateNotifierProvider<DestinasiListNotifier, DestinasiListState>((ref) {
      return DestinasiListNotifier(ApiService());
    });
