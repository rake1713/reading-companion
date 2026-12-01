import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/entry_validators.dart';

void main() {
  test('pages must be a number and not negative', () {
    expect(validatePages('abc'), isNotNull);
    expect(validatePages('-1'), isNotNull);
    expect(validatePages('12'), isNull);
  });

  test('pages read cannot be more than total pages', () {
    expect(validatePagesRead('500', '412'), 'More than 412 pages');
    expect(validatePagesRead('412', '412'), isNull);
  });
}
