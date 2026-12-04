import 'dart:convert';
import 'dart:typed_data';

typedef JsonMap = Map<String, Object?>;

JsonMap jsonObject(Object? value) {
  if (value is JsonMap) return value;
  throw const FormatException('Expected an object');
}

extension JsonFields on JsonMap {
  T read<T>(String key) {
    final value = this[key];
    if (containsKey(key) && value is T) return value;
    throw FormatException('Invalid field: $key');
  }

  T? readOptional<T>(String key) => containsKey(key) ? read<T>(key) : null;

  T readEnum<T extends Enum>(String key, List<T> values) {
    final name = read<String>(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    throw FormatException('Invalid field: $key');
  }

  List<T> readList<T>(String key, T Function(Object?) parse) =>
      read<List<Object?>>(key).map(parse).toList();
}

Uint8List decodeBase64(String value) {
  try {
    final bytes = base64Decode(value);
    if (base64Encode(bytes) == value) return bytes;
  } on FormatException {
    // Do not expose the input when rejecting a malformed key.
  }
  throw const FormatException('Invalid base64');
}

String jsonString(Object? value) {
  if (value is String) return value;
  throw const FormatException('Expected a string');
}
