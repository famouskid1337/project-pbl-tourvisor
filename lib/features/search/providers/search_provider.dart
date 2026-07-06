import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../shared/models/akomodasi_model.dart';
import '../../../shared/models/search_suggestion_model.dart';
import '../../../shared/models/destinasi_model.dart';

// State untuk suggestion (live search)
class SearchSuggestState {
  final List<SearchSuggestionModel> suggestions;
  final bool isLoading;

  SearchSuggestState({this.suggestions = const [], this.isLoading = false});

  SearchSuggestState copyWith({
    List<SearchSuggestionModel>? suggestions,
    bool? isLoading,
  }) {
    return SearchSuggestState(
      suggestions: suggestions ?? this.suggestions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SearchSuggestNotifier extends StateNotifier<SearchSuggestState> {
  final ApiService _api;

  SearchSuggestNotifier(this._api) : super(SearchSuggestState());

  Future<void> fetchSuggestions(String query) async {
    if (query.trim().length < 2) {
      state = SearchSuggestState();
      return;
    }
    state = state.copyWith(isLoading: true);
    try {
      final response = await _api.get(
        '/search/suggest',
        params: {'q': query},
      );
      final data = response.data['data'] as List;
      state = state.copyWith(
        isLoading: false,
        suggestions: data
            .map((e) => SearchSuggestionModel.fromJson(e))
            .toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, suggestions: []);
    }
  }

  void clear() {
    state = SearchSuggestState();
  }
}

final searchSuggestProvider =
    StateNotifierProvider<SearchSuggestNotifier, SearchSuggestState>((ref) {
      return SearchSuggestNotifier(ApiService());
    });

// State untuk hasil pencarian (halaman search results)
class SearchResultState {
  final List<AkomodasiModel> results;
  final bool isLoading;
  final String? error;
  final String query;

  SearchResultState({
    this.results = const [],
    this.isLoading = false,
    this.error,
    this.query = '',
  });

  SearchResultState copyWith({
    List<AkomodasiModel>? results,
    bool? isLoading,
    String? error,
    String? query,
  }) {
    return SearchResultState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      query: query ?? this.query,
    );
  }
}

class SearchResultNotifier extends StateNotifier<SearchResultState> {
  final ApiService _api;

  SearchResultNotifier(this._api) : super(SearchResultState());

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, error: null, query: query);
    try {
      final response = await _api.get('/search', params: {'q': query});
      final data = response.data['data'] as List;
      state = state.copyWith(
        isLoading: false,
        results: data.map((e) => AkomodasiModel.fromJson(e)).toList(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        results: [],
      );
    }
  }
}

final searchResultProvider =
    StateNotifierProvider<SearchResultNotifier, SearchResultState>((ref) {
      return SearchResultNotifier(ApiService());
    });

// Provider untuk explore destinations di search screen (reuse dari destinations)
final searchDestinationsProvider = FutureProvider<List<DestinasiModel>>((
  ref,
) async {
  final api = ApiService();
  final response = await api.get('/destinations');
  final data = response.data['data'] as List;
  return data.map((e) => DestinasiModel.fromJson(e)).toList();
});
