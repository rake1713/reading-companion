import 'package:reading_tracker/features/books/book.dart';

class BooksResult {
  const BooksResult({required this.items, required this.fromCache});

  final List<Book> items;
  final bool fromCache;
}
