import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';

import '../../fakes/fake_secure_store.dart';

ApiClient clientWith(MockClientHandler handler, {String? token}) => ApiClient(
  client: MockClient(handler),
  host: 'example.com',
  store: FakeSecureStore(token),
);

void main() {
  final url = Uri.https('example.com', '/shelf');

  test('404 becomes NotFoundException', () {
    final api = clientWith((_) async => http.Response('"Not found"', 404));
    expect(api.get(url), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException with the status', () {
    final api = clientWith((_) async => http.Response('oops', 500));
    expect(
      api.get(url),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException becomes NoConnectionException', () {
    final api = clientWith((_) async => throw const SocketException('off'));
    expect(api.get(url), throwsA(isA<NoConnectionException>()));
  });

  test('401 calls onUnauthorized and throws UnauthorizedException', () async {
    var called = false;
    final api = ApiClient(
      client: MockClient((_) async => http.Response('', 401)),
      host: 'example.com',
      onUnauthorized: () => called = true,
    );
    await expectLater(api.get(url), throwsA(isA<UnauthorizedException>()));
    expect(called, isTrue);
  });

  test('the token goes into the Authorization header', () async {
    String? header;
    final api = clientWith((request) async {
      header = request.headers['Authorization'];
      return http.Response('[]', 200);
    }, token: 'abc');
    await api.get(url);
    expect(header, 'Bearer abc');
  });
}
