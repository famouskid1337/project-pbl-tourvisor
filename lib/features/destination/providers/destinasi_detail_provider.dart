import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/destinasi_detail_model.dart';

class DestinasiDetailState {
  final bool isLoading;
  final DestinasiDetailModel? data;
  final String? error;
  final String activeFilter;

  const DestinasiDetailState({
    this.isLoading = false,
    this.data,
    this.error,
    this.activeFilter = 'all',
  });

  DestinasiDetailState copyWith({
    bool? isLoading,
    DestinasiDetailModel? data,
    String? error,
    String? activeFilter,
  }) {
    return DestinasiDetailState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
      activeFilter: activeFilter ?? this.activeFilter,
    );
  }
}

class DestinasiDetailNotifier
    extends StateNotifier<DestinasiDetailState> {
  final String slug;
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  DestinasiDetailNotifier(this.slug) : super(const DestinasiDetailState()) {
    fetch();
  }

  Future<void> fetch({String filter = 'all'}) async {
    state = state.copyWith(isLoading: true, error: null, activeFilter: filter);
    try {
      final params = <String, dynamic>{};
      if (filter == 'hotel') params['type'] = 'Hotel';
      if (filter == 'villa') params['type'] = 'Villa';
      if (filter == 'budget') params['price'] = 'budget';
      if (filter == 'luxury') params['price'] = 'luxury';
      if (filter == 'rating') params['sort'] = 'rating_desc';

      final response = await _dio.get(
        '/destinations/$slug',
        queryParameters: params,
      );
      final data = DestinasiDetailModel.fromJson(response.data['data']);
      state = state.copyWith(isLoading: false, data: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final destinasiDetailProvider = StateNotifierProvider.family
    <DestinasiDetailNotifier, DestinasiDetailState, String>(
  (ref, slug) => DestinasiDetailNotifier(slug),
);