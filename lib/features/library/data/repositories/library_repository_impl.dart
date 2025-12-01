import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/book.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/library_service.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LibraryService service;

  LibraryRepositoryImpl(this.service);

  @override
  Future<Either<Failure, List<Book>>> getBooks() async {
    try {
      final books = await service.getBooks();
      return Right(books);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Book>> updateBook(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final book = await service.updateBook(id, data);
      return Right(book);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBook(String id) async {
    try {
      await service.deleteBook(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> getPresignedUrl(String id) async {
    try {
      final url = await service.getPresignedUrl(id);
      return Right(url);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
