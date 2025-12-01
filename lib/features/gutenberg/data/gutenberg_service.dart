import 'package:dio/dio.dart';

class GutenbergBook {
  final int id;
  final String title;
  final List<GutenbergPerson> authors;
  final List<String> subjects;
  final List<String> languages;
  final Map<String, String> formats;
  final int downloadCount;

  GutenbergBook({
    required this.id,
    required this.title,
    required this.authors,
    required this.subjects,
    required this.languages,
    required this.formats,
    required this.downloadCount,
  });

  factory GutenbergBook.fromJson(Map<String, dynamic> json) {
    return GutenbergBook(
      id: json['id'],
      title: json['title'] ?? 'Unknown Title',
      authors:
          (json['authors'] as List?)
              ?.map((e) => GutenbergPerson.fromJson(e))
              .toList() ??
          [],
      subjects:
          (json['subjects'] as List?)?.map((e) => e.toString()).toList() ?? [],
      languages:
          (json['languages'] as List?)?.map((e) => e.toString()).toList() ?? [],
      formats: Map<String, String>.from(json['formats'] ?? {}),
      downloadCount: json['download_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'authors': authors.map((e) => e.toJson()).toList(),
      'subjects': subjects,
      'languages': languages,
      'formats': formats,
      'download_count': downloadCount,
    };
  }
}

class GutenbergPerson {
  final String name;
  final int? birthYear;
  final int? deathYear;

  GutenbergPerson({required this.name, this.birthYear, this.deathYear});

  factory GutenbergPerson.fromJson(Map<String, dynamic> json) {
    return GutenbergPerson(
      name: json['name'] ?? 'Unknown',
      birthYear: json['birth_year'],
      deathYear: json['death_year'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'birth_year': birthYear, 'death_year': deathYear};
  }
}

class GutenbergResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<GutenbergBook> results;

  GutenbergResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory GutenbergResponse.fromJson(Map<String, dynamic> json) {
    return GutenbergResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results:
          (json['results'] as List?)
              ?.map((e) => GutenbergBook.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class GutenbergService {
  final Dio _dio = Dio();
  static const String _baseUrl = 'https://gutendex.com/books';

  Future<GutenbergResponse> searchBooks({
    String query = '',
    int page = 1,
  }) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {'page': page, if (query.isNotEmpty) 'search': query},
      );

      return GutenbergResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch books from Gutendex: $e');
    }
  }

  Future<GutenbergResponse> getPopularBooks({int page = 1}) {
    return searchBooks(page: page);
  }
}
