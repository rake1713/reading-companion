import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';

import '../../fakes/fake_secure_store.dart';

Map<String, dynamic> entry(String id, String owner) => {
  'id': id,
  'bookKey': 'OL1W',
  'title': 'Book $id',
  'author': 'A',
  'status': 'want',
  'pagesRead': 0,
  'totalPages': 10,
  'startedAt': '2026-12-04T00:00:00.000',
  'rating': 0,
  'review': null,
  'owner': owner,
};

void main() {
  HttpShelfRepository repo(MockClientHandler handler, {String? email}) =>
      HttpShelfRepository(
        ApiClient(client: MockClient(handler), host: 'example.com'),
        FakeSecureStore('tok', email),
      );

  test('asks only for my entries and drops anyone else', () async {
    Uri? asked;
    final r = repo((request) async {
      asked = request.url;
      return http.Response(
        jsonEncode([entry('1', 'me@kbtu.kz'), entry('2', 'xme@kbtu.kz')]),
        200,
      );
    }, email: 'me@kbtu.kz');
    final list = await r.getAll();
    expect(asked?.queryParameters['owner'], 'me@kbtu.kz');
    expect(list.map((e) => e.id), ['1']);
  });

  test('404 from MockAPI means an empty shelf', () async {
    final r = repo(
      (_) async => http.Response('"Not found"', 404),
      email: 'new@kbtu.kz',
    );
    expect(await r.getAll(), isEmpty);
  });

  test('a new entry is saved with my email as owner', () async {
    Map<String, dynamic>? body;
    final r = repo((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({...body!, 'id': '9'}), 201);
    }, email: 'me@kbtu.kz');
    await r.create(
      ShelfEntry.fromBook(
        const Book(key: '/works/OL1W', title: 'B', authors: []),
      ),
    );
    expect(body?['owner'], 'me@kbtu.kz');
    expect(body?.containsKey('id'), isFalse);
  });

  test('not signed in: no request, empty shelf', () async {
    var called = false;
    final r = repo((_) async {
      called = true;
      return http.Response('[]', 200);
    });
    expect(await r.getAll(), isEmpty);
    expect(called, isFalse);
  });
}
