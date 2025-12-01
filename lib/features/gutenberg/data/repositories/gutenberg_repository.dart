import '../../../../core/network/api_client.dart';
import '../../../library/domain/entities/book.dart';
import '../../../library/data/models/book_model.dart';
import '../gutenberg_service.dart';

class GutenbergRepository {
  final GutenbergService _gutenbergService;
  final ApiClient _apiClient;

  GutenbergRepository(this._gutenbergService, this._apiClient);

  Future<GutenbergResponse> searchBooks({String query = '', int page = 1}) {
    return _gutenbergService.searchBooks(query: query, page: page);
  }

  Future<GutenbergResponse> getPopularBooks({int page = 1}) {
    return _gutenbergService.getPopularBooks(page: page);
  }

  Future<Book> importBook(GutenbergBook book) async {
    final response = await _apiClient.post(
      '/gutenberg/import',
      data: {'bookData': book.toJson()},
    );
    return BookModel.fromJson(response.data['book']);
  }
}
