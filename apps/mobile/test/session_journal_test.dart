import 'package:fluorine/protocol/models.dart';
import 'package:fluorine/ui/session_journal.dart';
import 'package:flutter_test/flutter_test.dart';

SessionSummary session(
  String id,
  int updatedAt, {
  String? label,
  SessionStatus status = SessionStatus.idle,
}) => SessionSummary(
  id: id,
  pid: updatedAt,
  cwd: '/work/$id',
  project: id,
  tmux: label == null ? null : TmuxInfo(pane: '%$updatedAt', label: label),
  model: null,
  status: status,
  lastLine: '',
  updatedAt: updatedAt,
);

void main() {
  final sessions = [
    session('not-tmux', 8),
    session('ruby-root', 6, label: 'ruby:2 dev'),
    session('fluorine', 7, label: 'fluorine:2 dev'),
    session(
      'ruby-edit',
      3,
      label: 'ruby:5 wm-ruby-edit',
      status: SessionStatus.waiting,
    ),
    session(
      'ruby-server',
      5,
      label: 'ruby:7 wm-ruby-server',
      status: SessionStatus.working,
    ),
  ];

  test('tmux siblings share a heading and questions rank first', () {
    final journal = sessionJournal(sessions);
    expect(journal.map((entry) => entry.workspace), ['ruby', null, null]);
    expect(
      journal.map(
        (entry) => entry.sessions.map((session) => session.id).toList(),
      ),
      [
        ['ruby-edit', 'ruby-root', 'ruby-server'],
        ['not-tmux'],
        ['fluorine'],
      ],
    );
  });

  test(
    'filtering keeps the workspace heading but hides nonmatching siblings',
    () {
      final journal = sessionJournal(sessions, filter: SessionStatus.working);
      expect(journal.single.workspace, 'ruby');
      expect(journal.single.sessions.single.id, 'ruby-server');
      expect(sessionJournal(sessions, filter: SessionStatus.error), isEmpty);
    },
  );
}
