import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  test('load fills items', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    expect(model.items, hasLength(2));
    expect(model.error, isNull);
  });

  test('the old list stays while a new load is running', () async {
    final model = ShelfModel(
      FakeShelfRepository(delay: const Duration(milliseconds: 10)),
    );
    await model.load();
    final next = model.load();
    expect(model.loading, isTrue);
    expect(model.items, hasLength(2));
    await next;
    expect(model.loading, isFalse);
  });

  test('no connection sets the error', () async {
    final model = ShelfModel(FakeShelfRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('add uses the entry the server returned, with its id', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    final created = await model.add(model.items.first.copyWith(id: ''));
    expect(created.id, isNotEmpty);
    expect(model.items.last.id, created.id);
  });

  test('remove takes the entry out after the server deleted it', () async {
    final model = ShelfModel(FakeShelfRepository());
    await model.load();
    await model.remove('1');
    expect(model.items.map((e) => e.id), ['2']);
  });
}
