import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';

void main() {
  testWidgets('error state shows Retry and Retry searches again', (
    tester,
  ) async {
    final repo = FakeBookRepository(fail: true);
    final model = BooksModel(repo);
    await model.search('dune');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: BooksScreen()),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repo.calls, 2);
  });
}
