import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/books_result.dart';

abstract interface class BookRepository {
  Future<BooksResult> search(String query, {int offset = 0});
  Future<BookDetails> getDetails(String id);
  Future<BooksResult?> lastSaved();
  Future<void> forgetSaved();
}
