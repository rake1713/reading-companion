import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

void main() {
  final json = {
    'id': '7',
    'bookKey': 'OL893414W',
    'title': 'Dune',
    'author': 'Frank Herbert',
    'status': 'reading',
    'pagesRead': 103,
    'totalPages': 412,
    'startedAt': '2026-11-20T00:00:00.000Z',
    'rating': 4,
    'review': null,
  };

  test('fromJson and toJson round-trip', () {
    final entry = ShelfEntry.fromJson(json);
    expect(entry.status, ReadingStatus.reading);
    expect(entry.startedAt.year, 2026);
    expect(entry.review, isNull);
    expect(ShelfEntry.fromJson(entry.toJson()).pagesRead, 103);
  });

  test('a number with a dot is still read as int', () {
    final entry = ShelfEntry.fromJson({...json, 'pagesRead': 103.0});
    expect(entry.pagesRead, 103);
  });

  test('fromJson with a wrong type names the field', () {
    expect(
      () => ShelfEntry.fromJson({...json, 'totalPages': '412'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('totalPages'),
        ),
      ),
    );
  });

  test('progress is pages read out of total, and 0 when total is 0', () {
    expect(ShelfEntry.fromJson(json).progress, 0.25);
    expect(ShelfEntry.fromJson({...json, 'totalPages': 0}).progress, 0);
  });

  test('status follows the pages', () {
    expect(ShelfEntry.statusFor(0, 412), ReadingStatus.want);
    expect(ShelfEntry.statusFor(1, 412), ReadingStatus.reading);
    expect(ShelfEntry.statusFor(412, 412), ReadingStatus.done);
    expect(ShelfEntry.statusFor(0, 0), ReadingStatus.want);
  });

  test('a status from the server is ignored, the pages decide', () {
    final entry = ShelfEntry.fromJson({...json, 'status': 'done'});
    expect(entry.status, ReadingStatus.reading);
    expect(entry.toJson()['status'], 'reading');
  });

  test('a new entry is not rated, stars show only with a rating', () {
    final entry = ShelfEntry.fromJson({...json, 'rating': 0});
    expect(entry.stars, isNull);
    expect(entry.copyWith(rating: 4).stars, '★ 4');
  });

  test('coverId is optional and builds the cover url', () {
    expect(ShelfEntry.fromJson(json).coverUrl, isNull);
    final withCover = ShelfEntry.fromJson({...json, 'coverId': 11481354});
    expect(withCover.coverUrl, contains('11481354-M.jpg'));
    expect(ShelfEntry.fromJson(withCover.toJson()).coverId, 11481354);
  });

  test('a review can be cleared', () {
    final entry = ShelfEntry.fromJson({...json, 'review': 'Good'});
    expect(entry.copyWith(rating: 5).review, 'Good');
    expect(entry.copyWith(clearReview: true).review, isNull);
  });
}
