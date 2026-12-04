import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluorine/protocol/crypto.dart';
import 'package:fluorine/protocol/messages.dart';

void main() {
  const seq = 1;
  final msg = const PromptMessage(
    'session-1',
    'Dart to TypeScript — π',
  ).toJson();
  final frame = seal(Uint8List(32), seq, msg);
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'envelope': {'seq': seq, 'msg': msg},
      'frame': frame,
    }),
  );
}
