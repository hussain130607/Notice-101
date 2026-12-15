import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Read flags saved on the device (`{ "n_001": true, ... }`), so read state
/// survives an app restart.
class NoticeLocalDataSource {
  NoticeLocalDataSource(this._prefs);

  static const storageKey = 'notices.read_flags.v1';

  final SharedPreferences _prefs;

  Map<String, bool> readFlags() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v == true));
    } on FormatException {
      return {};
    }
  }

  Future<void> setRead(String id, {required bool isRead}) =>
      setMany({id: isRead});

  Future<void> setMany(Map<String, bool> flags) async {
    final next = {...readFlags(), ...flags};
    await _prefs.setString(storageKey, jsonEncode(next));
  }

  Future<void> clear() => _prefs.remove(storageKey);
}
