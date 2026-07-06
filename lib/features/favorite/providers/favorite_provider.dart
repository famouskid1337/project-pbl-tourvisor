import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/favorite_model.dart';
import '../../../shared/services/auth_service.dart';

class FavoriteState {
  final bool isLoading;
  final List<FavoriteModel> favorites;
  final String? error;

  const FavoriteState({
    this.isLoading = false,
    this.favorites = const [],
    this.error,
  });

  FavoriteState copyWith({
    bool? isLoading,
    List<FavoriteModel>? favorites,
    String? error,
  }) {
    return FavoriteState(
      isLoading: isLoading ?? this.isLoading,
      favorites: favorites ?? this.favorites,
      error: error ?? this.error,
    );
  }
}

class FavoriteNotifier extends StateNotifier<FavoriteState> {
  final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  FavoriteNotifier() : super(const FavoriteState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final token = await AuthService.getToken();
      print('FAVORITE TOKEN: $token');
      final response = await _dio.get(
        '/favorites',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final favorites = (response.data['data'] as List)
          .map((e) => FavoriteModel.fromJson(e))
          .toList();
      state = state.copyWith(isLoading: false, favorites: favorites);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggle(int idAkomodasi) async {
    try {
      final token = await AuthService.getToken();
      await _dio.post(
        '/favorites/toggle',
        data: {'id_akomodasi': idAkomodasi},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      await fetch();
    } catch (e) {
      // handle error
    }
  }

  Future<void> remove(int idAkomodasi) async {
    try {
      final token = await AuthService.getToken();
      await _dio.delete(
        '/favorites/$idAkomodasi',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      state = state.copyWith(
        favorites: state.favorites
            .where((f) => f.idAkomodasi != idAkomodasi)
            .toList(),
      );
    } catch (e) {
      // handle error
    }
  }
  
  bool isFavorite(int idAkomodasi) {
    return state.favorites.any((f) => f.idAkomodasi == idAkomodasi);
  }
}

final favoriteProvider = StateNotifierProvider<FavoriteNotifier, FavoriteState>(
  (ref) => FavoriteNotifier(),
);
