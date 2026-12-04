import 'package:flutter/foundation.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_repository.dart';

class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo);

  final ShelfRepository _repo;

  List<ShelfEntry> items = const [];
  ApiException? error;
  bool loading = false;
  bool refreshing = false;

  List<ShelfEntry> itemsWith(ReadingStatus? status) {
    if (status == null) return items;
    return [
      for (final e in items)
        if (e.status == status) e,
    ];
  }

  Future<void> refresh() async {
    refreshing = true;
    await load();
    refreshing = false;
  }

  void clear() {
    _version++;
    items = const [];
    error = null;
    notifyListeners();
  }

  int _version = 0;

  Future<void> load() async {
    final mine = ++_version;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final fresh = await _repo.getAll();
      if (mine == _version) items = fresh;
    } on ApiException catch (e) {
      if (mine == _version) error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  int countWith(ReadingStatus? status) => itemsWith(status).length;

  ShelfEntry? byId(String id) {
    for (final e in items) {
      if (e.id == id) return e;
    }
    return null;
  }

  ShelfEntry? findByBook(String bookKey) {
    for (final e in items) {
      if (e.bookKey == bookKey) return e;
    }
    return null;
  }

  Future<ShelfEntry> add(ShelfEntry entry) async {
    final existing = findByBook(entry.bookKey);
    if (existing != null) return existing;
    final created = await _repo.create(entry);
    _version++;
    items = [...items, created];
    notifyListeners();
    return created;
  }

  Future<ShelfEntry> save(ShelfEntry entry) async {
    final updated = await _repo.update(entry);
    _version++;
    items = [for (final e in items) e.id == updated.id ? updated : e];
    notifyListeners();
    return updated;
  }

  Future<ShelfEntry> addPages(ShelfEntry e, int pages) {
    final read = e.pagesRead + pages;
    return save(
      e.copyWith(pagesRead: read > e.totalPages ? e.totalPages : read),
    );
  }

  Future<ShelfEntry> finish(ShelfEntry e) =>
      save(e.copyWith(pagesRead: e.totalPages));

  Future<void> remove(String id) async {
    await _repo.delete(id);
    _version++;
    items = [
      for (final e in items)
        if (e.id != id) e,
    ];
    notifyListeners();
  }
}
