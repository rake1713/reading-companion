import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/entry_details_screen.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  Future<void> pumpDetails(WidgetTester tester, {required double width}) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final shelf = ShelfModel(FakeShelfRepository());
    await shelf.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: shelf),
          ChangeNotifierProvider(
            create: (_) => BooksModel(FakeBookRepository()),
          ),
        ],
        child: MaterialApp(home: EntryDetailsScreen(entry: shelf.items.first)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows my progress and the catalogue book', (tester) async {
    await pumpDetails(tester, width: 400);
    expect(find.text('29% read · 292 pages left'), findsOneWidget);
    expect(find.text('A book from the fake catalogue.'), findsOneWidget);
    expect(find.byType(Row), findsWidgets);
  });

  testWidgets('two columns at 600 px and wider', (tester) async {
    await pumpDetails(tester, width: 900);
    final progress = tester.getTopLeft(find.text('29% read · 292 pages left'));
    final book = tester.getTopLeft(
      find.text('A book from the fake catalogue.'),
    );
    expect(book.dx, greaterThan(progress.dx + 200));
  });
}
