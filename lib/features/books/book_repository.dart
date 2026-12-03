import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/api/json.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/books_cache.dart';
import 'package:reading_tracker/features/books/books_result.dart';

abstract interface class BookRepository {
  Future<BooksResult> search(String query, {int offset = 0});
  Future<BookDetails> getDetails(String id);
  Future<BooksResult?> lastSaved();
}

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);

  final ApiClient _api;
  final BooksCache _cache;

  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,number_of_pages_median';

  static const pageSize = 20;

  Future<BooksResult> _fetch(String query, int offset) async {
    final data = await _api.get(
      _api.uri('/search.json', {
        'q': query,
        'limit': '$pageSize',
        'offset': '$offset',
        'fields': _fields,
      }),
    );
    try {
      final json = data as Map<String, dynamic>;
      return BooksResult(
        query: query,
        items: [
          for (final item in json['docs'] as List)
            Book.fromJson(item as Map<String, dynamic>),
        ],
        fromCache: false,
        total: read<num>(json, 'numFound').toInt(),
      );
    } catch (e) {
      throw BadResponseException('books: $e');
    }
  }

  @override
  Future<BooksResult> search(String query, {int offset = 0}) async {
    if (offset > 0) return _fetch(query, offset);
    try {
      final fresh = await _fetch(query, 0);
      await _cache.save(query, fresh.items);
      return fresh;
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
