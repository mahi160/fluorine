import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import 'connection/pairing_store.dart';
import 'connection/service.dart';
import 'protocol/models.dart';
import 'screens/chat_screen.dart';
import 'screens/pair_screen.dart';
import 'screens/sessions_screen.dart';
import 'state/store.dart';
import 'ui/theme.dart';
import 'ui/theme_cache.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeConnectionService();
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final _store = FluorineStore();
  late final _paired = _bootstrap();
  FluorineTheme? _cachedTheme;

  @override
  void initState() {
    super.initState();
    _store.themeChanges.addListener(_persistTheme);
  }

  void _persistTheme() {
    if (_store.theme case final theme?) unawaited(cacheTheme(theme));
  }

  Future<bool> _bootstrap() async {
    final cachedTheme = await loadCachedTheme();
    if (mounted) setState(() => _cachedTheme = cachedTheme);
    if (await loadPairing() == null) return false;
    if (await startService() is! ServiceRequestSuccess) {
      throw StateError('Could not start the connection service');
    }
    return true;
  }

  @override
  void dispose() {
    _store.themeChanges.removeListener(_persistTheme);
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store.themeChanges,
      builder: (context, _) => MaterialApp(
        title: 'Fluorine',
        theme: buildTheme(_store.theme ?? _cachedTheme ?? fallbackTheme),
        home: FutureBuilder<bool>(
          future: _paired,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text('Could not start Fluorine. Reopen the app to retry.'),
                ),
              );
            }
            return switch (snapshot.data) {
              true => SessionsScreen(store: _store),
              false => const PairScreen(),
              null => const Scaffold(body: Center(child: CircularProgressIndicator())),
            };
          },
        ),
        routes: {
          PairScreen.route: (_) => const PairScreen(),
          SessionsScreen.route: (_) => SessionsScreen(store: _store),
          ChatScreen.route: (context) {
            final sessionId = ModalRoute.of(context)?.settings.arguments;
            return sessionId is String
                ? ChatScreen(sessionId: sessionId, store: _store)
                : SessionsScreen(store: _store);
          },
        },
      ),
    );
  }
}
