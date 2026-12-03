import 'package:reading_tracker/core/api/api_exception.dart';

abstract interface class AuthRepository {
  Future<String> login(String email, String password);
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(seconds: 1)});

  final Duration delay;

  @override
  Future<String> login(String email, String password) async {
    if (delay > Duration.zero) await Future.delayed(delay);
    if (password != 'reading2026') throw const UnauthorizedException();
    return 'tok_${email.hashCode}';
  }
}
