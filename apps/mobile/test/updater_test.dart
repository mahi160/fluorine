import 'package:fluorine/update/updater.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> release(String tag, {String asset = 'fluorine.apk'}) => {
  'tag_name': tag,
  'assets': [
    {'name': 'notes.txt', 'browser_download_url': 'https://example.test/notes'},
    {'name': asset, 'browser_download_url': 'https://example.test/$tag.apk'},
  ],
};

void main() {
  test('offers only a newer release that has the APK', () {
    final update = newerRelease(release('v0.10.0'), '0.9.3');
    expect(update?.version, '0.10.0');
    expect(update?.apk, Uri.parse('https://example.test/v0.10.0.apk'));

    for (final (json, installed) in [
      (release('v0.9.3'), '0.9.3'),
      (release('v0.9.2'), '0.9.3'),
      (release('v1.0.0', asset: 'app.apk'), '0.9.3'),
      (release('1.0.0'), '0.9.3'),
      (release('v1.0'), '0.9.3'),
      (release('v1.0.0'), '0.9'),
      (<String, Object?>{'tag_name': 'v1.0.0'}, '0.9.3'),
    ]) {
      expect(
        newerRelease(json, installed),
        isNull,
        reason: '$json vs $installed',
      );
    }
  });
}
