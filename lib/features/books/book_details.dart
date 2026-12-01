import 'package:reading_tracker/core/api/json.dart';
import 'package:reading_tracker/features/books/book_link.dart';

class BookDetails {
  const BookDetails({
    required this.key,
    required this.title,
    this.description,
    this.subjects = const [],
    this.links = const [],
  });

  final String key;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<BookLink> links;

  String get pageUrl => 'https://openlibrary.org$key';

  static String? _text(Object? value) => switch (value) {
    String s => s,
    {'value': String s} => s,
    _ => null,
  };

  factory BookDetails.fromJson(Map<String, dynamic> json) => BookDetails(
    key: read<String>(json, 'key'),
    title: read<String>(json, 'title'),
    description: _text(json['description']),
    subjects: [for (final s in read<List?>(json, 'subjects') ?? const []) '$s'],
    links: [
      for (final l in read<List?>(json, 'links') ?? const [])
        BookLink.fromJson(l as Map<String, dynamic>),
    ],
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'description': description,
    'subjects': subjects,
    'links': [for (final l in links) l.toJson()],
  };

  BookDetails copyWith({String? title, String? description}) => BookDetails(
    key: key,
    title: title ?? this.title,
    description: description ?? this.description,
    subjects: subjects,
    links: links,
  );
}
