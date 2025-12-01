import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/api_client_provider.dart';
import '../../data/gutenberg_service.dart';
import '../../data/repositories/gutenberg_repository.dart';

final gutenbergServiceProvider = Provider<GutenbergService>((ref) {
  return GutenbergService();
});

final gutenbergRepositoryProvider = Provider<GutenbergRepository>((ref) {
  return GutenbergRepository(
    ref.watch(gutenbergServiceProvider),
    ref.watch(apiClientProvider),
  );
});

class GutenbergState {
  final List<GutenbergBook> books;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final int page;
  final int? totalCount;

  GutenbergState({
    this.books = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.page = 1,
    this.totalCount,
  });

  GutenbergState copyWith({
    List<GutenbergBook>? books,
    bool? isLoading,
    String? error,
    String? searchQuery,
    int? page,
    int? totalCount,
  }) {
    return GutenbergState(
      books: books ?? this.books,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class GutenbergNotifier extends Notifier<GutenbergState> {
  late GutenbergRepository _repository;

  @override
  GutenbergState build() {
    _repository = ref.watch(gutenbergRepositoryProvider);
    return GutenbergState();
  }

  Future<void> search(String query) async {
    state = state.copyWith(
      isLoading: true,
      searchQuery: query,
      page: 1,
      error: null,
    );
    try {
      final response = await _repository.searchBooks(query: query, page: 1);
      state = state.copyWith(
        isLoading: false,
        books: response.results,
        totalCount: response.count,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadPopular() async {
    state = state.copyWith(
      isLoading: true,
      searchQuery: '',
      page: 1,
      error: null,
    );
    try {
      final response = await _repository.getPopularBooks(page: 1);
      state = state.copyWith(
        isLoading: false,
        books: response.results,
        totalCount: response.count,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading) return;
    final nextPage = state.page + 1;
    state = state.copyWith(isLoading: true);
    try {
      final response = await _repository.searchBooks(
        query: state.searchQuery,
        page: nextPage,
      );
      state = state.copyWith(
        isLoading: false,
        books: [...state.books, ...response.results],
        page: nextPage,
        totalCount: response.count,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> importBook(GutenbergBook book) async {
    await _repository.importBook(book);
  }
}

final gutenbergProvider = NotifierProvider<GutenbergNotifier, GutenbergState>(
  GutenbergNotifier.new,
);
