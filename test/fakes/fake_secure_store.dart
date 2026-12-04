import 'package:reading_tracker/core/storage/secure_store.dart';

class FakeSecureStore extends SecureStore {
  FakeSecureStore([this.token, this.email]);

  String? token;
  String? email;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveEmail(String e) async => email = e;

  @override
  Future<String?> readEmail() async => email;

  @override
  Future<void> clear() async {
    token = null;
    email = null;
  }
}
