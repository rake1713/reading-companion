import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_details.dart';

void main() {
  final json = {
    'key': '/works/OL893414W',
    'title': 'Dune',
    'author_name': ['Frank Herbert'],
    'first_publish_year': 1965,
    'cover_i': 11481354,
    'number_of_pages_median': 412,
  };

  test('Book.fromJson reads a search result and toJson goes back', () {
    final book = Book.fromJson(json);
    expect(book.id, 'OL893414W');
    expect(book.author, 'Frank Herbert');
    expect(book.year, 1965);
    expect(Book.fromJson(book.toJson()).title, 'Dune');
  });

  test('Book.fromJson with a wrong type names the field', () {
    final broken = {...json, 'cover_i': '11481354'};
    expect(
      () => Book.fromJson(broken),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('cover_i'),
        ),
      ),
    );
  });

  test('BookDetails reads nested links and a description object', () {
    final details = BookDetails.fromJson({
      'key': '/works/OL82563W',
      'title': 'Harry Potter',
      'description': {'type': '/type/text', 'value': 'A boy wizard.'},
      'links': [
        {
          'title': 'Wikipedia',
          'url': 'https://en.wikipedia.org',
          'type': {'key': '/type/link'},
        },
      ],
    });
    expect(details.description, 'A boy wizard.');
    expect(details.links.single.title, 'Wikipedia');
    expect(details.subjects, isEmpty);
  });

  test('BookDetails with a wrong type throws', () {
    expect(
      () => BookDetails.fromJson({'key': '/works/X', 'title': 42}),
      throwsA(isA<FormatException>()),
    );
  });
}
