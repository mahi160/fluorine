import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import 'connection/pairing_store.dart';
import 'connection/service.dart';
import 'screens/pair_screen.dart';
import 'screens/sessions_screen.dart';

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
  late final _paired = _bootstrap();

  Future<bool> _bootstrap() async {
    if (await loadPairing() == null) return false;
    if (await startService() is! ServiceRequestSuccess) {
      throw StateError('Could not start the connection service');
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fluorine',
      home: FutureBuilder<bool>(
        future: _paired,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'Could not start Fluorine. Reopen the app to retry.',
                ),
              ),
            );
          }
          return switch (snapshot.data) {
            true => const SessionsScreen(),
            false => const PairScreen(),
            null => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          };
        },
      ),
      routes: {
        PairScreen.route: (_) => const PairScreen(),
        SessionsScreen.route: (_) => const SessionsScreen(),
      },
    );
  }
}
