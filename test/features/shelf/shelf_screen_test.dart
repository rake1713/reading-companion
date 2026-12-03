import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

void main() {
  testWidgets('error state shows Retry and Retry loads again', (tester) async {
    final repo = FakeShelfRepository(fail: true);
    final model = ShelfModel(repo);
    await model.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ShelfScreen()),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repo.calls, 2);
  });

  testWidgets('delete asks, removes, and Undo brings the book back', (
    tester,
  ) async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ShelfScreen()),
      ),
    );

    await tester.drag(find.text('Dune'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsOneWidget);
    expect(model.items, hasLength(2));
  });
}
