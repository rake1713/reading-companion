import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/widgets/status_chips.dart';

void main() {
  testWidgets('chips show counts and report the tapped status', (tester) async {
    ReadingStatus? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusChips(
            selected: null,
            countOf: (s) => s == null ? 3 : 1,
            onSelected: (s) => tapped = s,
          ),
        ),
      ),
    );
    expect(find.text('All · 3'), findsOneWidget);
    await tester.tap(find.text('Reading · 1'));
    expect(tapped, ReadingStatus.reading);
  });
}
