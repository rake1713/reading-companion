import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/main.dart';

import 'fakes/fake_secure_store.dart';

void main() {
  Widget app(AuthModel auth) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider(create: (_) => BooksModel(FakeBookRepository())),
      ChangeNotifierProvider(create: (_) => ShelfModel(FakeShelfRepository())),
    ],
    child: const App(),
  );

  testWidgets('signed out opens Sign in, sign-in opens Books', (tester) async {
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      FakeSecureStore(),
    );
    await tester.pumpWidget(app(auth));
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Books'), findsNothing);

    await auth.login('a@kbtu.kz', 'reading2026');
    await tester.pump();
    expect(find.text('Books'), findsOneWidget);
  });

  testWidgets('sign out goes back to Sign in', (tester) async {
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      FakeSecureStore('tok'),
      signedIn: true,
    );
    await tester.pumpWidget(app(auth));
    expect(find.text('Books'), findsOneWidget);

    await auth.logout();
    await tester.pump();
    expect(find.text('Sign in'), findsWidgets);
  });
}
