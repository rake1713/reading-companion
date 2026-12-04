import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';

void main() {
  test('search fills items', () async {
    final model = BooksModel(FakeBookRepository());
    await model.search('dune');
    expect(model.items.single.title, 'Dune');
    expect(model.error, isNull);
    expect(model.loading, isFalse);
  });

  test('starts empty and sends no request', () {
    final repo = FakeBookRepository();
    final model = BooksModel(repo);
    expect(model.isStart, isTrue);
    expect(repo.calls, 0);
  });

  test('restored books are marked until the next search', () async {
    final model = BooksModel(
      FakeBookRepository(),
      query: 'dune',
      items: const [Book(key: '/works/X', title: 'Saved', authors: [])],
    );
    expect(model.restored, isTrue);
    await model.reload();
    expect(model.restored, isFalse);
    expect(model.items.single.title, 'Dune');
  });

  test('reload with an empty query sends no request', () async {
    final repo = FakeBookRepository();
    await BooksModel(repo).reload();
    expect(repo.calls, 0);
  });

  test('no connection sets the error and keeps loading false', () async {
    final model = BooksModel(FakeBookRepository(fail: true));
    await model.search('dune');
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('recent searches: newest first, no repeats, at most five', () {
    var list = <String>[];
    for (final q in ['a', 'b', 'c', 'b', 'd', 'e', 'f']) {
      list = BooksModel.withRecent(list, q);
    }
    expect(list, ['f', 'e', 'd', 'b', 'c']);
  });

  test('a successful search is remembered and saved', () async {
    List<String>? saved;
    final model = BooksModel(
      FakeBookRepository(),
      onRecentChanged: (list) => saved = list,
    );
    await model.search('dune');
    expect(model.recent, ['dune']);
    expect(saved, ['dune']);
  });

  test('clear goes back to the start screen', () async {
    final model = BooksModel(FakeBookRepository());
    await model.search('dune');
    model.clear();
    expect(model.isStart, isTrue);
  });

  test('a recent search can be removed, or all of them', () async {
    List<String>? saved;
    final model = BooksModel(
      FakeBookRepository(),
      recent: const ['dune', 'harry'],
      onRecentChanged: (list) => saved = list,
    );
    model.removeRecent('dune');
    expect(model.recent, ['harry']);
    expect(saved, ['harry']);
    model.clearRecent();
    expect(model.recent, isEmpty);
    expect(saved, isEmpty);
  });

  test('forget wipes the search, the history and the saved file', () async {
    List<String>? saved;
    final repo = FakeBookRepository();
    final model = BooksModel(
      repo,
      recent: const ['dune'],
      onRecentChanged: (list) => saved = list,
    );
    await model.search('harry');
    await model.forget();
    expect(model.isStart, isTrue);
    expect(model.recent, isEmpty);
    expect(saved, isEmpty);
    expect(repo.forgotten, 1);
  });
}
