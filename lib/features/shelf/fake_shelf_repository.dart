import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_repository.dart';

class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;
  int calls = 0;
  int _nextId = 3;

  final _items = [
    ShelfEntry(
      id: '1',
      bookKey: 'OL893414W',
      title: 'Dune',
      author: 'Frank Herbert',
      status: ReadingStatus.reading,
      pagesRead: 120,
      totalPages: 412,
      startedAt: DateTime(2026, 11, 20),
      rating: 4,
      review: 'Slow start, great world.',
    ),
    ShelfEntry(
      id: '2',
      bookKey: 'OL27448W',
      title: 'The Lord of the Rings',
      author: 'J.R.R. Tolkien',
      status: ReadingStatus.want,
      pagesRead: 0,
      totalPages: 1193,
      startedAt: DateTime(2026, 12, 1),
      rating: 3,
    ),
  ];

  Future<void> _wait() async {
    calls++;
    if (delay > Duration.zero) await Future.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    await _wait();
    return List.of(_items);
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    await _wait();
    for (final e in _items) {
      if (e.id == id) return e;
    }
    throw const NotFoundException();
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    await _wait();
    final saved = entry.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await _wait();
    final i = _items.indexWhere((e) => e.id == entry.id);
    if (i == -1) throw const NotFoundException();
    _items[i] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeWhere((e) => e.id == id);
  }
}
