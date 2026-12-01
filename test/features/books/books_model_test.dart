import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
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

  test('no connection sets the error and keeps loading false', () async {
    final model = BooksModel(FakeBookRepository(fail: true));
    await model.search('dune');
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
