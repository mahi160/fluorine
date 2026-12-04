import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import '../connection/connector.dart';
import '../connection/pairing_store.dart';
import '../connection/service.dart';
import '../protocol/models.dart';
import '../state/store.dart';
import '../ui/theme.dart';
import '../widgets/session_card.dart';
import 'chat_screen.dart';
import 'pair_screen.dart';

enum _Menu { pair, disconnect }

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key, required this.store});
  static const route = '/sessions';
  final FluorineStore store;

  Future<void> _select(BuildContext context, _Menu action) async {
    try {
      if (await stopService() is! ServiceRequestSuccess) {
        throw StateError('Could not stop the connection');
      }
      if (action == _Menu.pair) {
        await deletePairing();
        store.resetPairing();
        if (context.mounted) {
          unawaited(Navigator.pushReplacementNamed<void, void>(context, PairScreen.route));
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not change the connection.')),
        );
      }
    }
  }

  Future<void> _connect(BuildContext context) async {
    if (await startService() is ServiceRequestSuccess || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not start the connection.')),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final palette = store.theme ?? fallbackTheme;
      final colors = Theme.of(context).colorScheme;
      final status = store.connection;
      final (label, color) = switch (status.state) {
        BrokerState.connected => ('Connected', themeColor(palette.success, fallbackTheme.success)),
        BrokerState.connecting => ('Reconnecting…', themeColor(palette.warning, fallbackTheme.warning)),
        BrokerState.disconnected || BrokerState.notPaired => ('Disconnected', colors.error),
      };
      final online = status.state == BrokerState.connected;
      final stopped = status.state == BrokerState.disconnected || status.state == BrokerState.notPaired;
      final sessions = [...store.sessions]..sort((a, b) {
        final waitingA = a.status == SessionStatus.waiting;
        final waitingB = b.status == SessionStatus.waiting;
        if (waitingA != waitingB) return waitingA ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
      return Scaffold(
        appBar: AppBar(
          title: const Text('fluorine'),
          actions: [
            Tooltip(
              message: status.host == null ? label : '$label: ${status.host}',
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.circle, size: 10, color: color),
              ),
            ),
            PopupMenuButton<_Menu>(
              onSelected: (action) => unawaited(_select(context, action)),
              itemBuilder: (_) => const [
                PopupMenuItem(value: _Menu.pair, child: Text('Re-pair')),
                PopupMenuItem(value: _Menu.disconnect, child: Text('Disconnect')),
              ],
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              if (!online)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(child: Text(label)),
                      if (stopped)
                        TextButton(
                          onPressed: () => unawaited(_connect(context)),
                          child: const Text('Connect'),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: sessions.isEmpty
                    ? const Center(child: Text('No pi sessions. Start pi in tmux.'))
                    : Opacity(
                        opacity: online ? 1 : .58,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: sessions.length,
                          itemBuilder: (context, index) => SessionCard(
                            session: sessions[index],
                            palette: palette,
                            onTap: () => Navigator.pushNamed<void>(
                              context, ChatScreen.route, arguments: sessions[index].id,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
