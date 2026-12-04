import 'dart:convert';
import 'dart:typed_data';

import 'package:fluorine/connection/pairing_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts a Fluorine QR with a host and rejects unrelated or incomplete codes', () {
    final valid = {
      'v': 1,
      'k': base64Encode(Uint8List(32)),
      'p': 47821,
      'h': ['fluorine.local'],
    };
    expect(parsePairingCode(jsonEncode(valid))?.hosts, ['fluorine.local']);
    expect(parsePairingCode('https://example.test'), isNull);
    expect(parsePairingCode(jsonEncode({...valid, 'v': 2})), isNull);
    expect(parsePairingCode(jsonEncode({...valid, 'p': 0})), isNull);
    expect(parsePairingCode(jsonEncode({...valid, 'h': <String>[]})), isNull);
    expect(parsePairingCode(jsonEncode({...valid, 'k': 'AAAA'})), isNull);
  });
}
