import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:material_ui/material_ui.dart';

import '../connection/connector.dart';
import '../connection/pairing_store.dart';
import '../connection/service.dart';
import '../protocol/models.dart';
import '../state/store.dart';
import '../ui/session_journal.dart';
import '../ui/theme.dart';
import '../widgets/session_card.dart';
import '../widgets/signal_mark.dart';
import 'chat_screen.dart';
import 'pair_screen.dart';

enum _Menu { pair, disconnect }

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key, required this.store});
  static const route = '/sessions';
  final FluorineStore store;

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  SessionStatus? _filter;
  FluorineStore get store => widget.store;

  Future<void> _select(BuildContext context, _Menu action) async {
    try {
      if (await stopService() is! ServiceRequestSuccess) {
        throw StateError('Could not stop the connection');
      }
      if (action == _Menu.pair) {
        await deletePairing();
        store.resetPairing();
        if (context.mounted) {
          unawaited(
            Navigator.pushReplacementNamed<void, void>(
              context,
              PairScreen.route,
            ),
          );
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
    if (await startService() is ServiceRequestSuccess || !context.mounted) {
      return;
    }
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
        BrokerState.connected => (
          'Connected',
          themeColor(palette.success, fallbackTheme.success),
        ),
        BrokerState.connecting => (
          'Reconnecting…',
          themeColor(palette.warning, fallbackTheme.warning),
        ),
        BrokerState.disconnected ||
        BrokerState.notPaired => ('Disconnected', colors.error),
      };
      final online = status.state == BrokerState.connected;
      final stopped =
          status.state == BrokerState.disconnected ||
          status.state == BrokerState.notPaired;
      final sessions = store.sessions;
      final counts = <SessionStatus, int>{};
      for (final session in sessions) {
        counts.update(session.status, (count) => count + 1, ifAbsent: () => 1);
      }
      final visible = sessionJournal(sessions, filter: _filter);
      return Scaffold(
        appBar: AppBar(
          toolbarHeight: 62,
          title: const Row(
            children: [SignalMark(), SizedBox(width: 8), Text('fluorine')],
          ),
          actions: [
            PopupMenuButton<_Menu>(
              onSelected: (action) => unawaited(_select(context, action)),
              itemBuilder: (_) => const [
                PopupMenuItem(value: _Menu.pair, child: Text('Re-pair')),
                PopupMenuItem(
                  value: _Menu.disconnect,
                  child: Text('Disconnect'),
                ),
              ],
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        online && status.host != null
                            ? 'Connected to ${status.host}'
                            : label,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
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
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                online
                                    ? 'No active sessions'
                                    : 'Waiting for the Mac',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                online ? 'Start pi in tmux on your Mac.' : 'Sessions appear when the connection is restored.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: visible.isEmpty ? 2 : visible.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return _journalHeader(context, counts, palette);
                          }
                          if (visible.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Text('No sessions with this status.'),
                            );
                          }
                          final entry = visible[index - 1];
                          final workspace = entry.workspace;
                          if (workspace == null) {
                            return _sessionRow(
                              context,
                              entry.sessions.single,
                              palette,
                            );
                          }
                          final waiting = entry.sessions
                              .where(
                                (session) =>
                                    session.status == SessionStatus.waiting,
                              )
                              .length;
                          final count = entry.sessions.length;
                          return ExpansionTile(
                            key: PageStorageKey(workspace),
                            initiallyExpanded: true,
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(left: 12),
                            title: Text(
                              workspace,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${count == 1 ? '1 session' : '$count sessions'}'
                              '${waiting > 0 ? ' · $waiting need${waiting == 1 ? 's' : ''} you' : ''}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            children: [
                              for (final session in entry.sessions)
                                _sessionRow(context, session, palette),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _sessionRow(
    BuildContext context,
    SessionSummary session,
    FluorineTheme palette,
  ) => SessionCard(
    key: ValueKey(session.id),
    session: session,
    palette: palette,
    onTap: () => Navigator.pushNamed<void>(
      context,
      ChatScreen.route,
      arguments: session.id,
    ),
  );

  Widget _journalHeader(
    BuildContext context,
    Map<SessionStatus, int> counts,
    FluorineTheme palette,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sessions', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 2,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _filter == null,
              showCheckmark: false,
              onSelected: (_) => setState(() => _filter = null),
            ),
            for (final status in [
              SessionStatus.waiting,
              SessionStatus.working,
              SessionStatus.idle,
              if (counts.containsKey(SessionStatus.error) ||
                  _filter == SessionStatus.error)
                SessionStatus.error,
            ])
              ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SessionStatusChip(status: status, palette: palette),
                    const SizedBox(width: 6),
                    Text('${counts[status] ?? 0}'),
                  ],
                ),
                selected: _filter == status,
                showCheckmark: false,
                onSelected: (selected) => setState(() {
                  _filter = selected ? status : null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Recent activity', style: theme.textTheme.titleSmall),
        const Divider(),
      ],
    );
  }
}
