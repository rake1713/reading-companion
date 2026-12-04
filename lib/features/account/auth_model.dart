import 'package:flutter/foundation.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/auth_repository.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store, {this._signedIn = false});

  final AuthRepository _repo;
  final SecureStore _store;
  bool _signedIn;

  bool get signedIn => _signedIn;

  bool expired = false;

  Future<void> login(String email, String password) async {
    final token = await _repo.login(email, password);
    await _store.saveToken(token);
    await _store.saveEmail(email.trim().toLowerCase());
    _signedIn = true;
    expired = false;
    notifyListeners();
  }

  Future<void> expire() async {
    expired = true;
    await logout();
  }

  Future<void> logout() async {
    await _store.clear();
    _signedIn = false;
    notifyListeners();
  }
}
