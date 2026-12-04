import 'package:reading_tracker/core/api/json.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';

class ShelfEntry {
  const ShelfEntry({
    required this.id,
    required this.bookKey,
    required this.title,
    required this.author,
    required this.pagesRead,
    required this.totalPages,
    required this.startedAt,
    required this.rating,
    this.review,
    this.coverId,
  });

  final String id;
  final String bookKey;
  final String title;
  final String author;
  final int pagesRead;
  final int totalPages;
  final DateTime startedAt;
  final int rating;
  final String? review;
  final int? coverId;

  String? get coverUrl => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  bool get isNew => id.isEmpty;

  static ReadingStatus statusFor(int pagesRead, int totalPages) {
    if (totalPages > 0 && pagesRead >= totalPages) return ReadingStatus.done;
    if (pagesRead > 0) return ReadingStatus.reading;
    return ReadingStatus.want;
  }

  ReadingStatus get status => statusFor(pagesRead, totalPages);

  String? get stars => rating == 0 ? null : '★ $rating';

  double get progress =>
      totalPages == 0 ? 0 : (pagesRead / totalPages).clamp(0, 1).toDouble();

  factory ShelfEntry.fromBook(Book book) => ShelfEntry(
    id: '',
    bookKey: book.id,
    title: book.title,
    author: book.author,
    pagesRead: 0,
    totalPages: book.pages ?? 0,
    startedAt: DateTime.now(),
    rating: 0,
    coverId: book.coverId,
  );

  factory ShelfEntry.fromJson(Map<String, dynamic> json) => ShelfEntry(
    id: read<String>(json, 'id'),
    bookKey: read<String>(json, 'bookKey'),
    title: read<String>(json, 'title'),
    author: read<String>(json, 'author'),
    pagesRead: read<num>(json, 'pagesRead').toInt(),
    totalPages: read<num>(json, 'totalPages').toInt(),
    startedAt: DateTime.parse(read<String>(json, 'startedAt')),
    rating: read<num>(json, 'rating').toInt(),
    review: read<String?>(json, 'review'),
    coverId: read<num?>(json, 'coverId')?.toInt(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookKey': bookKey,
    'title': title,
    'author': author,
    'status': status.name,
    'pagesRead': pagesRead,
    'totalPages': totalPages,
    'startedAt': startedAt.toIso8601String(),
    'rating': rating,
    'review': review,
    'coverId': coverId,
  };

  ShelfEntry copyWith({
    String? id,
    int? pagesRead,
    int? totalPages,
    DateTime? startedAt,
    int? rating,
    String? review,
    bool clearReview = false,
  }) => ShelfEntry(
    id: id ?? this.id,
    bookKey: bookKey,
    title: title,
    author: author,
    pagesRead: pagesRead ?? this.pagesRead,
    totalPages: totalPages ?? this.totalPages,
    startedAt: startedAt ?? this.startedAt,
    rating: rating ?? this.rating,
    review: clearReview ? null : review ?? this.review,
    coverId: coverId,
  );
}
