import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../protocol/json.dart';
import '../protocol/models.dart';

const _storage = FlutterSecureStorage();
const _pairingKey = 'pairing';

Future<PairingPayload?> loadPairing() async {
  final saved = await _storage.read(key: _pairingKey);
  if (saved == null) return null;
  try {
    return PairingPayload.fromJson(jsonObject(jsonDecode(saved)));
  } on FormatException {
    return null;
  }
}
