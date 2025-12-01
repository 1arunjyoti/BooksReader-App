import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/book.dart';

abstract class LibraryRepository {
  Future<Either<Failure, List<Book>>> getBooks();
  Future<Either<Failure, Book>> updateBook(
    String id,
    Map<String, dynamic> data,
  );
  Future<Either<Failure, void>> deleteBook(String id);
  Future<Either<Failure, String>> getPresignedUrl(String id);
}
