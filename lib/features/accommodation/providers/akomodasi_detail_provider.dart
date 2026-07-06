import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../shared/models/akomodasi_detail_model.dart';

class AkomodasiDetailState {
  final AkomodasiDetailModel? data;
  final bool isLoading;
  final String? error;

  AkomodasiDetailState({this.data, this.isLoading = false, this.error});

  AkomodasiDetailState copyWith({
    AkomodasiDetailModel? data,
    bool? isLoading,
    String? error,
  }) {
    return AkomodasiDetailState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AkomodasiDetailNotifier extends StateNotifier<AkomodasiDetailState> {
  final ApiService _api;

  AkomodasiDetailNotifier(this._api)
    : super(AkomodasiDetailState(isLoading: true));

  Future<void> fetchDetail(String slug) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.get('/accommodations/$slug');
      state = state.copyWith(
        isLoading: false,
        data: AkomodasiDetailModel.fromJson(response.data['data']),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final akomodasiDetailProvider = StateNotifierProvider.family<
    AkomodasiDetailNotifier, AkomodasiDetailState, String>((ref, slug) {
  final notifier = AkomodasiDetailNotifier(ApiService());
  notifier.fetchDetail(slug);
  return notifier;
});