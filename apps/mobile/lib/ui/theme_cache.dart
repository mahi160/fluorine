import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../protocol/json.dart';
import '../protocol/models.dart';

const _key = 'fluorine.theme';
final _prefs = SharedPreferencesAsync();

Future<FluorineTheme?> loadCachedTheme() async {
  try {
    final data = await _prefs.getString(_key);
    return data == null ? null : FluorineTheme.fromJson(jsonObject(jsonDecode(data)));
  } on FormatException {
    return null;
  } on PlatformException {
    return null;
  }
}

Future<void> cacheTheme(FluorineTheme theme) async {
  try {
    await _prefs.setString(_key, jsonEncode(theme.toJson()));
  } on PlatformException {
    // A cache failure should not affect the current theme.
  }
}
