import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/api/json.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);
  Future<ShelfEntry> create(ShelfEntry entry);
  Future<ShelfEntry> update(ShelfEntry entry);
  Future<void> delete(String id);
}

class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  ShelfEntry _parse(Object? data, String where) {
    try {
      return ShelfEntry.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      throw badResponse('$where: $e');
    }
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    final owner = await _store.readEmail();
    if (owner == null) return const [];
    final Object? data;
    try {
      data = await _api.get(_api.uri('/shelf', {'owner': owner}));
    } on NotFoundException {
      return const [];
    }
    if (data is! List) throw badResponse('shelf: not a list');
    return [
      for (final item in data)
        if (item is Map<String, dynamic> && item['owner'] == owner)
          _parse(item, 'shelf'),
    ];
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    final data = await _api.get(_api.uri('/shelf/$id'));
    return _parse(data, 'shelf/$id');
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    final body = entry.toJson()
      ..remove('id')
      ..['owner'] = await _store.readEmail();
    final data = await _api.post(_api.uri('/shelf'), body);
    return _parse(data, 'shelf (create)');
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final data = await _api.put(_api.uri('/shelf/${entry.id}'), entry.toJson());
    return _parse(data, 'shelf/${entry.id} (update)');
  }

  @override
  Future<void> delete(String id) => _api.delete(_api.uri('/shelf/$id'));
}
