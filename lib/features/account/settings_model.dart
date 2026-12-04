import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    this.welcomeSeen = true,
    this.status,
    this.avatarPath,
  });

  final SharedPreferencesAsync _prefs;

  bool dark;
  bool welcomeSeen;
  ReadingStatus? status;
  String? avatarPath;

  Future<void> setWelcomeSeen() async {
    welcomeSeen = true;
    notifyListeners();
    await _prefs.setBool('welcomeSeen', true);
  }

  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setStatus(ReadingStatus? s) async {
    status = s;
    notifyListeners();
    if (s == null) {
      await _prefs.remove('statusFilter');
    } else {
      await _prefs.setString('statusFilter', s.name);
    }
  }

  Future<void> clearAvatar() async {
    avatarPath = null;
    notifyListeners();
    await _prefs.remove('avatarPath');
  }

  Future<void> setAvatar(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }
}
