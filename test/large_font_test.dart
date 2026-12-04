import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';
import 'package:reading_tracker/features/account/login_screen.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/entry_details_screen.dart';
import 'package:reading_tracker/features/shelf/entry_form_screen.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

import 'fakes/fake_secure_store.dart';

void main() {
  late ShelfModel shelf;
  late BooksModel books;

  Future<void> pumpBig(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: shelf),
          ChangeNotifierProvider.value(value: books),
          ChangeNotifierProvider(
            create: (_) => AuthModel(
              FakeAuthRepository(delay: Duration.zero),
              FakeSecureStore(),
            ),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!, // MaterialApp always passes the navigator here
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    shelf = ShelfModel(FakeShelfRepository());
    await shelf.load();
    books = BooksModel(FakeBookRepository());
    await books.search('the');
  });

  testWidgets('sign in fits with the largest font', (tester) async {
    await pumpBig(tester, const LoginScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('books fit with the largest font', (tester) async {
    await pumpBig(tester, const BooksScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('shelf fits with the largest font', (tester) async {
    await pumpBig(tester, const ShelfScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('entry screen and form fit with the largest font', (
    tester,
  ) async {
    await pumpBig(tester, EntryDetailsScreen(entry: shelf.items.first));
    expect(tester.takeException(), isNull);
    await pumpBig(tester, EntryFormScreen(entry: shelf.items.first));
    expect(tester.takeException(), isNull);
  });
}
