import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/books/books_cache.dart';

void main() {
  test('parse reads the query and the books', () {
    final saved = BooksCache.parse(
      '{"query": "dune", "items": [{"key": "/works/OL1W", "title": "Dune"}]}',
    );
    expect(saved?.query, 'dune');
    expect(saved?.items.single.title, 'Dune');
  });

  test('an old or broken file is ignored, not a crash', () {
    expect(
      BooksCache.parse('[{"key": "/works/OL1W", "title": "Dune"}]'),
      isNull,
    );
    expect(BooksCache.parse('not json'), isNull);
    expect(BooksCache.parse('{"query": 1, "items": []}'), isNull);
  });
}
