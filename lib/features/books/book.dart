import 'package:reading_tracker/core/api/json.dart';

class Book {
  const Book({
    required this.key,
    required this.title,
    required this.authors,
    this.year,
    this.coverId,
    this.pages,
  });

  final String key;
  final String title;
  final List<String> authors;
  final int? year;
  final int? coverId;
  final int? pages;

  String get id => key.split('/').last;

  String get author => authors.isEmpty ? 'Unknown author' : authors.join(', ');

  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    key: read<String>(json, 'key'),
    title: read<String>(json, 'title'),
    authors: [
      for (final a in read<List?>(json, 'author_name') ?? const []) '$a',
    ],
    year: read<num?>(json, 'first_publish_year')?.toInt(),
    coverId: read<num?>(json, 'cover_i')?.toInt(),
    pages: read<num?>(json, 'number_of_pages_median')?.toInt(),
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'author_name': authors,
    'first_publish_year': year,
    'cover_i': coverId,
    'number_of_pages_median': pages,
  };

  Book copyWith({String? title, List<String>? authors, int? pages}) => Book(
    key: key,
    title: title ?? this.title,
    authors: authors ?? this.authors,
    year: year,
    coverId: coverId,
    pages: pages ?? this.pages,
  );
}
