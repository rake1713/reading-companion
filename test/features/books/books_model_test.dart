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
}
