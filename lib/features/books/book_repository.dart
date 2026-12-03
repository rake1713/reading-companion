import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/books_cache.dart';
import 'package:reading_tracker/features/books/books_result.dart';

abstract interface class BookRepository {
  Future<BooksResult> search(String query);
  Future<BookDetails> getDetails(String id);
  Future<BooksResult?> lastSaved();
}

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);

  final ApiClient _api;
  final BooksCache _cache;

  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,number_of_pages_median';

  Future<List<Book>> _fetch(String query) async {
    final data = await _api.get(
      _api.uri('/search.json', {'q': query, 'limit': '20', 'fields': _fields}),
    );
    try {
      final docs = (data as Map<String, dynamic>)['docs'] as List;
      return [
        for (final item in docs) Book.fromJson(item as Map<String, dynamic>),
      ];
    } catch (e) {
      throw BadResponseException('books: $e');
    }
  }

  @override
  Future<BooksResult> search(String query) async {
    try {
      final fresh = await _fetch(query);
      await _cache.save(query, fresh);
      return BooksResult(query: query, items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return BooksResult(
        query: saved.query,
        items: saved.items,
        fromCache: true,
      );
    }
  }

  @override
  Future<BooksResult?> lastSaved() async {
    final saved = await _cache.load();
    if (saved == null) return null;
    return BooksResult(
      query: saved.query,
      items: saved.items,
      fromCache: false,
    );
  }

  @override
  Future<BookDetails> getDetails(String id) async {
    final data = await _api.get(_api.uri('/works/$id.json'));
    try {
      return BookDetails.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      throw BadResponseException('works/$id: $e');
    }
  }
}
