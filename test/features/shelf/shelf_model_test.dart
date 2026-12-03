import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  test('load fills items', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    expect(model.items, hasLength(2));
    expect(model.error, isNull);
  });

  test('the old list stays while a new load is running', () async {
    final model = ShelfModel(
      FakeShelfRepository(delay: const Duration(milliseconds: 10)),
    );
    await model.load();
    final next = model.load();
    expect(model.loading, isTrue);
    expect(model.items, hasLength(2));
    await next;
    expect(model.loading, isFalse);
  });

  test('a book cannot be added twice', () async {
    final repo = FakeShelfRepository();
    final model = ShelfModel(repo);
    await model.load();
    final dune = model.items.first;
    final again = await model.add(dune.copyWith(id: ''));
    expect(again.id, dune.id);
    expect(model.items, hasLength(2));
    expect(repo.calls, 1);
  });

  test('findByBook finds the entry of a catalogue book', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    expect(model.findByBook('OL893414W')?.title, 'Dune');
    expect(model.findByBook('OL0W'), isNull);
  });

  test('countWith counts entries per status', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    expect(model.countWith(null), 2);
    expect(model.countWith(ReadingStatus.reading), 1);
    expect(model.countWith(ReadingStatus.done), 0);
  });

  test('no connection sets the error', () async {
    final model = ShelfModel(FakeShelfRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('add uses the entry the server returned, with its id', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    final created = await model.add(
      ShelfEntry.fromBook(
        const Book(key: '/works/OL1W', title: 'New', authors: []),
      ),
    );
    expect(created.id, isNotEmpty);
    expect(model.items, hasLength(3));
    expect(model.items.last.id, created.id);
  });

  test('remove takes the entry out after the server deleted it', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    await model.remove('1');
    expect(model.items.map((e) => e.id), ['2']);
  });

  test('addPages moves the progress and never passes the total', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    final dune = model.items.first;
    final more = await model.addPages(dune, 25);
    expect(more.pagesRead, 145);
    expect(model.byId(dune.id)?.pagesRead, 145);

    final last = await model.addPages(more.copyWith(pagesRead: 405), 25);
    expect(last.pagesRead, 412);
    expect(last.status, ReadingStatus.done);
  });

  test('finish reads every page', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    final done = await model.finish(model.items.first);
    expect(done.pagesRead, done.totalPages);
    expect(done.status, ReadingStatus.done);
  });
}
