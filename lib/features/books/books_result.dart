import 'package:reading_tracker/features/books/book.dart';

class BooksResult {
  const BooksResult({
    required this.query,
    required this.items,
    required this.fromCache,
    int? total,
  }) : total = total ?? items.length;

  final String query;
  final List<Book> items;
  final bool fromCache;
  final int total;
}
