import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';

void main() {
  testWidgets('first start shows the hint and Start search focuses the field', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BooksModel(FakeBookRepository()),
        child: const MaterialApp(home: BooksScreen()),
      ),
    );
    expect(
      find.text('Type a title or an author to find a book.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Start search'));
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus, isTrue);
  });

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

  testWidgets('a query shorter than 3 letters is not sent', (tester) async {
    final repo = FakeBookRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BooksModel(repo),
        child: const MaterialApp(home: BooksScreen()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'go');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text('Type at least 3 letters'), findsOneWidget);
    expect(repo.calls, 0);
  });
}
