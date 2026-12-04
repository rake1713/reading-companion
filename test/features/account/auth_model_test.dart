import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/fake_auth_repository.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  test('login saves the token and signs in', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(FakeAuthRepository(delay: Duration.zero), store);
    await auth.login('a@kbtu.kz', 'reading2026');
    expect(auth.signedIn, isTrue);
    expect(store.token, isNotNull);
  });

  test('a wrong password is Unauthorized and keeps the user out', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(FakeAuthRepository(delay: Duration.zero), store);
    await expectLater(
      auth.login('a@kbtu.kz', 'wrong-pass'),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('logout deletes the token', () async {
    final store = FakeSecureStore('tok');
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: true,
    );
    await auth.logout();
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('expire signs out and remembers why', () async {
    final store = FakeSecureStore('tok');
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: true,
    );
    await auth.expire();
    expect(auth.signedIn, isFalse);
    expect(auth.expired, isTrue);
    await auth.login('a@kbtu.kz', 'reading2026');
    expect(auth.expired, isFalse);
  });

  test('login remembers the email for the shelf owner', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(FakeAuthRepository(delay: Duration.zero), store);
    await auth.login('me@kbtu.kz', 'reading2026');
    expect(store.email, 'me@kbtu.kz');
    await auth.logout();
    expect(store.email, isNull);
  });

  test(
    'the email is saved in lower case, so the shelf owner never splits',
    () async {
      final store = FakeSecureStore();
      final auth = AuthModel(FakeAuthRepository(delay: Duration.zero), store);
      await auth.login(' Me@KBTU.kz ', 'reading2026');
      expect(store.email, 'me@kbtu.kz');
    },
  );
}
