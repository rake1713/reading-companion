import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';
import 'package:reading_tracker/features/account/login_screen.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  testWidgets('a wrong password shows the server error', (tester) async {
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      FakeSecureStore(),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => ShelfModel(FakeShelfRepository()),
          ),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'a@kbtu.kz');
    await tester.enterText(find.byType(TextFormField).last, 'wrong-pass');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Wrong email or password'), findsOneWidget);
    expect(auth.signedIn, isFalse);
  });
}
