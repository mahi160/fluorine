import 'package:material_ui/material_ui.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});
  static const route = '/sessions';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fluorine')),
    body: const Center(child: Text('Waiting for pi sessions…')),
  );
}
