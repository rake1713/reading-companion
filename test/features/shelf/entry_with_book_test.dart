import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_link.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/entry_with_book.dart';

void main() {
  final entry = ShelfEntry(
    id: '1',
    bookKey: 'OL893414W',
    title: 'Dune',
    author: 'Frank Herbert',
    status: ReadingStatus.reading,
    pagesRead: 103,
    totalPages: 412,
    startedAt: DateTime(2026, 11, 5),
    rating: 4,
  );

  test('joins my progress with the catalogue book', () {
    const book = BookDetails(
      key: '/works/OL893414W',
      title: 'Dune',
      description: 'Desert planet.',
      subjects: ['Fiction'],
      links: [BookLink(title: 'Wiki', url: 'https://example.com')],
    );
    final view = EntryWithBook(entry, book);
    expect(view.progressText, '25% read · 309 pages left');
    expect(view.startedText, 'Started 2026-11-05');
    expect(view.description, 'Desert planet.');
    expect(view.links.single.title, 'Wiki');
  });

  test('without the catalogue book only my data is shown', () {
    final view = EntryWithBook(entry, null);
    expect(view.description, isNull);
    expect(view.subjects, isEmpty);
    expect(view.links, isEmpty);
  });

  test('pages left never goes below zero', () {
    final view = EntryWithBook(entry.copyWith(pagesRead: 500), null);
    expect(view.pagesLeft, 0);
  });
}
