import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../protocol/json.dart';

const _latestRelease =
    'https://api.github.com/repos/mahi160/fluorine/releases/latest';
const _channel = MethodChannel('dev.fluorine/update');

typedef Release = ({String version, Uri apk});

List<int>? _parseVersion(String value) {
  final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)$').firstMatch(value);
  return match == null
      ? null
      : [for (var i = 1; i <= 3; i++) int.parse(match[i]!)];
}

/// Returns the release when it is newer than [installed] and has `fluorine.apk`.
Release? newerRelease(JsonMap json, String installed) {
  final tag = json['tag_name'];
  final assets = json['assets'];
  if (tag is! String || !tag.startsWith('v') || assets is! List) return null;
  final version = tag.substring(1);
  final next = _parseVersion(version);
  final current = _parseVersion(installed);
  if (next == null || current == null) return null;
  final newer = next[0] != current[0]
      ? next[0] > current[0]
      : next[1] != current[1]
      ? next[1] > current[1]
      : next[2] > current[2];
  if (!newer) return null;
  for (final asset in assets) {
    if (asset case {
      'name': 'fluorine.apk',
      'browser_download_url': final String url,
    }) {
      return (version: version, apk: Uri.parse(url));
    }
  }
  return null;
}

Future<Release?> checkForUpdate() async {
  final installed = await _channel.invokeMethod<String>('version');
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(_latestRelease));
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    // GitHub answers 404 until the first release exists.
    if (response.statusCode == HttpStatus.notFound) return null;
    if (response.statusCode != HttpStatus.ok || installed == null) {
      throw HttpException('Release check failed: ${response.statusCode}');
    }
    return newerRelease(jsonObject(jsonDecode(body)), installed);
  } finally {
    client.close();
  }
}

/// Downloads the APK and opens the installer. Returns false when Android
/// first needs the user to allow installs from Fluorine.
Future<bool> installUpdate(
  Release release,
  void Function(double? progress) onProgress,
) async {
  final cache = await _channel.invokeMethod<String>('cacheDir');
  if (cache == null) throw StateError('No cache directory');
  final file = File('$cache/updates/fluorine.apk');
  await file.parent.create(recursive: true);
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(release.apk)).close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Download failed: ${response.statusCode}');
    }
    final total = response.contentLength;
    var received = 0;
    final sink = file.openWrite();
    try {
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        onProgress(total > 0 ? received / total : null);
      }
    } finally {
      await sink.close();
    }
  } finally {
    client.close();
  }
  return await _channel.invokeMethod<bool>('install') ?? false;
}
