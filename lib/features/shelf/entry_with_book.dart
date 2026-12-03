import 'package:reading_tracker/features/books/book_details.dart';
import 'package:reading_tracker/features/books/book_link.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

class EntryWithBook {
  const EntryWithBook(this.entry, this.book);

  final ShelfEntry entry;
  final BookDetails? book;

  int get pagesLeft {
    final left = entry.totalPages - entry.pagesRead;
    return left < 0 ? 0 : left;
  }

  String get progressText =>
      '${(entry.progress * 100).round()}% read · $pagesLeft pages left';

  String get startedText {
    final d = entry.startedAt;
    return 'Started ${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  String? get description => book?.description;

  List<String> get subjects => book?.subjects.take(6).toList() ?? const [];

  List<BookLink> get links => book?.links ?? const [];
}
