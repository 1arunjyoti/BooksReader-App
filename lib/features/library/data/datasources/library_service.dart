import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/book_model.dart';

/// Library Service
/// Handles fetching books from the server
class LibraryService {
  final ApiClient _apiClient;

  LibraryService(this._apiClient);

  /// Get all books for the authenticated user
  Future<List<BookModel>> getBooks() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.books);
      final data = response.data;

      // Offload parsing to a background isolate
      return await compute(_parseBooks, data);
    } catch (e) {
      if (kDebugMode) {
        print('❌ LibraryService Error: $e');
      }
      rethrow;
    }
  }

  /// Static method for compute
  static List<BookModel> _parseBooks(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data.containsKey('books')) {
        // data['books'] is the list
      }
    }

    final booksJson = data is Map<String, dynamic>
        ? (data['books'] as List<dynamic>?)
        : (data as List<dynamic>?);

    if (booksJson == null) {
      return [];
    }

    final books = <BookModel>[];
    for (final item in booksJson) {
      try {
        if (item is! Map<String, dynamic>) continue;

        final json = Map<String, dynamic>.from(item);

        // Patch missing fileType if needed
        if (json['fileType'] == null) {
          if (json['fileName'] != null) {
            final fileName = json['fileName'] as String;
            final ext = fileName.split('.').last;
            json['fileType'] = ext;
          } else {
            json['fileType'] = 'unknown';
          }
        }

        // Patch missing author if needed
        if (json['author'] == null) {
          json['author'] = 'Unknown Author';
        }

        // Map fileUrl to assetPath if assetPath is missing
        if (json['assetPath'] == null && json['fileUrl'] != null) {
          json['assetPath'] = json['fileUrl'];
        }

        books.add(BookModel.fromJson(json));
      } catch (e) {
        // Skip invalid books
        continue;
      }
    }
    return books;
  }

  Future<BookModel> updateBook(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.patch(
        '${ApiEndpoints.books}/$id',
        data: data,
      );
      return BookModel.fromJson(response.data['book']);
    } catch (e) {
      if (kDebugMode) {
        print('❌ LibraryService Update Error: $e');
      }
      rethrow;
    }
  }

  Future<void> deleteBook(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.books}/$id');
    } catch (e) {
      rethrow;
    }
  }

  Future<String> getPresignedUrl(String id) async {
    try {
      final response = await _apiClient.get(
        '${ApiEndpoints.books}/$id/presigned-url',
      );
      return response.data['presignedUrl'];
    } catch (e) {
      rethrow;
    }
  }
}
