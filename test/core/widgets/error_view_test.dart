import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/widgets/error_view.dart';

void main() {
  Future<void> show(WidgetTester tester, ApiException e) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ErrorView(error: e, onRetry: () {}),
      ),
    ),
  );

  testWidgets('every error has its own message', (tester) async {
    await show(tester, const NoConnectionException());
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await show(tester, const ServerException(503));
    expect(find.text('Server error (503)'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await show(tester, const NotFoundException());
    expect(find.text('Go back'), findsOneWidget);

    await show(tester, const BadResponseException('books: title'));
    expect(find.textContaining('Something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('Go back on 404 closes the screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: ErrorView(
                    error: const NotFoundException(),
                    onRetry: () {},
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });
}
