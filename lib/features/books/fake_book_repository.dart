import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_link.dart';
import 'package:reading_tracker/features/books/book_repository.dart';
import 'package:reading_tracker/features/books/books_result.dart';

class FakeBookRepository implements BookRepository {
  FakeBookRepository({
    this.fail = false,
    this.delay = Duration.zero,
    this.saved,
  });

  final bool fail;
  final Duration delay;
  final BooksResult? saved;
  int calls = 0;

  static const _books = [
    Book(
      key: '/works/OL893414W',
      title: 'Dune',
      authors: ['Frank Herbert'],
      year: 1965,
      pages: 412,
    ),
    Book(
      key: '/works/OL27448W',
      title: 'The Lord of the Rings',
      authors: ['J.R.R. Tolkien'],
      year: 1954,
      pages: 1193,
    ),
    Book(
      key: '/works/OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: ['J. K. Rowling'],
      year: 1997,
      pages: 302,
    ),
  ];

  Future<void> _wait() async {
    calls++;
    if (delay > Duration.zero) await Future.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<BooksResult> search(String query, {int offset = 0}) async {
    await _wait();
    final q = query.toLowerCase();
    return BooksResult(
      query: query,
      items: [
        for (final b in _books)
          if (b.title.toLowerCase().contains(q) ||
              b.author.toLowerCase().contains(q))
            b,
      ],
      fromCache: false,
    );
  }

  int forgotten = 0;

  @override
  Future<BooksResult?> lastSaved() async => saved;

  @override
  Future<void> forgetSaved() async => forgotten++;

  @override
  Future<BookDetails> getDetails(String id) async {
    await _wait();
    for (final b in _books) {
      if (b.id == id) {
        return BookDetails(
          key: b.key,
          title: b.title,
          description: 'A book from the fake catalogue.',
          subjects: const ['Fiction', 'Classic'],
          links: const [
            BookLink(title: 'Wikipedia', url: 'https://en.wikipedia.org'),
          ],
        );
      }
    }
    throw const NotFoundException();
  }
}
