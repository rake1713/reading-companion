import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_repository.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_result.dart';

class SlowRepository implements BookRepository {
  final pending = <Completer<BooksResult>>[];

  @override
  Future<BooksResult> search(String query, {int offset = 0}) {
    final c = Completer<BooksResult>();
    pending.add(c);
    return c.future;
  }

  @override
  Future<BookDetails> getDetails(String id) => throw UnimplementedError();

  @override
  Future<BooksResult?> lastSaved() async => null;

  @override
  Future<void> forgetSaved() async {}
}

BooksResult page(int from) => BooksResult(
  query: 'x',
  items: [
    for (var i = from; i < from + 2; i++)
      Book(key: '/works/OL${i}W', title: 'Book $i', authors: const []),
  ],
  fromCache: false,
  total: 4,
);

void main() {
  test('an old next page is ignored after a new search', () async {
    final repo = SlowRepository();
    final model = BooksModel(repo);

    final first = model.search('x');
    repo.pending[0].complete(page(0));
    await first;

    final more = model.loadMore();
    final again = model.search('x');
    repo.pending[2].complete(page(0));
    await again;
    repo.pending[1].complete(page(2));
    await more;

    expect(model.items.map((b) => b.title), ['Book 0', 'Book 1']);
  });

  test('clear while a search is running does not leave a spinner', () async {
    final repo = SlowRepository();
    final model = BooksModel(repo);
    final running = model.search('x');
    model.clear();
    repo.pending[0].complete(page(0));
    await running;
    expect(model.loading, isFalse);
    expect(model.isStart, isTrue);
  });
}
