import 'package:fluorine/protocol/models.dart';
import 'package:fluorine/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('maps the broker colors onto the dark Material color scheme', () {
    const remote = FluorineTheme(
      name: 'remote',
      bg: '#010203',
      surface: '#040506',
      text: '#e0dfde',
      muted: '#a0a1a2',
      accent: '#aabbcc',
      success: '#98bb6c',
      warning: '#e6c384',
      error: '#ff3344',
    );
    final scheme = buildTheme(remote).colorScheme;
    expect(scheme.brightness, Brightness.dark);
    expect(scheme.surface, const Color(0xff010203));
    expect(scheme.surfaceContainer, const Color(0xff040506));
    expect(scheme.onSurface, const Color(0xffe0dfde));
    expect(scheme.onSurfaceVariant, const Color(0xffa0a1a2));
    expect(scheme.primary, const Color(0xffaabbcc));
    expect(scheme.error, const Color(0xffff3344));
  });
}
