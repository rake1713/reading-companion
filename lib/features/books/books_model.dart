import 'package:flutter/foundation.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_repository.dart';

class BooksModel extends ChangeNotifier {
  BooksModel(
    this._repo, {
    this.query = '',
    this.items = const [],
    this.recent = const [],
    this.onRecentChanged,
  }) : itemsQuery = query,
       restored = items.isNotEmpty;

  final BookRepository _repo;
  final void Function(List<String> recent)? onRecentChanged;

  String query;
  List<Book> items;
  String itemsQuery;
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  int total = 0;
  bool loadingMore = false;
  ApiException? moreError;

  bool get hasMore => !fromCache && items.length < total;

  bool restored;
  List<String> recent;

  static List<String> withRecent(List<String> recent, String q) => [
    q,
    for (final r in recent)
      if (r != q) r,
  ].take(5).toList();

  bool get isStart => query.isEmpty && items.isEmpty;

  int _search = 0;

  Future<void> search(String q) async {
    final mine = ++_search;
    query = q;
    restored = false;
    loading = true;
    loadingMore = false;
    error = null;
    moreError = null;
    notifyListeners();
    try {
      final result = await _repo.search(q);
      if (mine != _search) return;
      items = result.items;
      itemsQuery = result.query;
      fromCache = result.fromCache;
      if (!result.fromCache) {
        recent = withRecent(recent, q);
        onRecentChanged?.call(recent);
      }
      total = result.total;
    } on ApiException catch (e) {
      if (mine != _search) return;
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (loading || loadingMore || !hasMore) return;
    final q = query;
    final mine = _search;
    loadingMore = true;
    moreError = null;
    notifyListeners();
    try {
      final result = await _repo.search(q, offset: items.length);
      if (mine != _search) return;
      items = [...items, ...result.items];
      total = result.total;
    } on ApiException catch (e) {
      if (mine != _search) return;
      moreError = e;
    }
    loadingMore = false;
    notifyListeners();
  }

  void removeRecent(String q) {
    recent = [
      for (final r in recent)
        if (r != q) r,
    ];
    onRecentChanged?.call(recent);
    notifyListeners();
  }

  void clearRecent() {
    recent = const [];
    onRecentChanged?.call(recent);
    notifyListeners();
  }

  Future<void> forget() async {
    clear();
    clearRecent();
    await _repo.forgetSaved();
  }

  void clear() {
    _search++;
    loading = false;
    loadingMore = false;
    query = '';
    items = const [];
    error = null;
    fromCache = false;
    restored = false;
    notifyListeners();
  }

  Future<void> reload() async {
    if (query.isEmpty) return;
    await search(query);
  }

  Future<BookDetails> details(String id) => _repo.getDetails(id);
}
