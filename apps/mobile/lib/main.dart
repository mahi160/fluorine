import 'package:material_ui/material_ui.dart';

import 'connection/service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeConnectionService();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
