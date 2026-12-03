import 'package:flutter/foundation.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_repository.dart';

class BooksModel extends ChangeNotifier {
  BooksModel(this._repo, {this.query = '', this.items = const []})
    : itemsQuery = query;

  final BookRepository _repo;

  String query;
  List<Book> items;
  String itemsQuery;
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  bool get isStart => query.isEmpty && items.isEmpty;

  Future<void> search(String q) async {
    query = q;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.search(q);
      if (q != query) return;
      items = result.items;
      itemsQuery = result.query;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (q != query) return;
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> reload() async {
    if (query.isEmpty) return;
    await search(query);
  }

  Future<BookDetails> details(String id) => _repo.getDetails(id);
}
