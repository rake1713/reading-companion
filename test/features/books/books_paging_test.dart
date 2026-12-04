import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_repository.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_result.dart';

class PagedRepository implements BookRepository {
  PagedRepository({this.failOffset});

  final int? failOffset;
  final offsets = <int>[];

  @override
  Future<BooksResult> search(String query, {int offset = 0}) async {
    offsets.add(offset);
    if (offset == failOffset) throw const NoConnectionException();
    return BooksResult(
      query: query,
      items: [
        for (var i = offset; i < offset + 2; i++)
          Book(key: '/works/OL${i}W', title: 'Book $i', authors: const []),
      ],
      fromCache: false,
      total: 4,
    );
  }

  @override
  Future<BookDetails> getDetails(String id) => throw UnimplementedError();

  @override
  Future<BooksResult?> lastSaved() async => null;

  @override
  Future<void> forgetSaved() async {}
}

void main() {
  test('loadMore asks for the next offset and appends', () async {
    final repo = PagedRepository();
    final model = BooksModel(repo);
    await model.search('x');
    expect(model.hasMore, isTrue);

    await model.loadMore();
    expect(repo.offsets, [0, 2]);
    expect(model.items.map((b) => b.title), [
      'Book 0',
      'Book 1',
      'Book 2',
      'Book 3',
    ]);
    expect(model.hasMore, isFalse);
  });

  test('loadMore at the end sends nothing', () async {
    final repo = PagedRepository();
    final model = BooksModel(repo);
    await model.search('x');
    await model.loadMore();
    await model.loadMore();
    expect(repo.offsets, [0, 2]);
  });

  test('a failed page keeps the list and shows moreError', () async {
    final model = BooksModel(PagedRepository(failOffset: 2));
    await model.search('x');
    await model.loadMore();
    expect(model.items, hasLength(2));
    expect(model.moreError, isA<NoConnectionException>());
    expect(model.error, isNull);
  });
}
