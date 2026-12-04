import 'package:material_ui/material_ui.dart';

import '../protocol/models.dart';
import '../ui/theme.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.palette,
    required this.onTap,
  });
  final SessionSummary session;
  final FluorineTheme palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (label, color) = switch (session.status) {
      SessionStatus.idle => ('Idle', colors.onSurfaceVariant),
      SessionStatus.working => ('Working', colors.primary),
      SessionStatus.waiting => (
        'Needs you',
        themeColor(palette.warning, fallbackTheme.warning),
      ),
      SessionStatus.error => ('Error', colors.error),
    };
    final secondary = theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    return Card(
      color: colors.surfaceContainer,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.tmux?.label ?? 'no tmux',
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(label),
                    labelStyle: TextStyle(color: color),
                    side: BorderSide(color: color.withAlpha(100)),
                    avatar: session.status == SessionStatus.working
                        ? SizedBox.square(
                            dimension: 14,
                            child: CircularProgressIndicator(color: color, strokeWidth: 2),
                          )
                        : null,
                  ),
                ],
              ),
              Text(session.project, style: secondary),
              const SizedBox(height: 8),
              Text(session.lastLine, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.model ?? 'No model',
                      style: secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(_age(session.updatedAt), style: secondary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _age(int updatedAt) {
  final elapsed = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(updatedAt));
  if (elapsed.inDays >= 1) return '${elapsed.inDays}d';
  if (elapsed.inHours >= 1) return '${elapsed.inHours}h';
  if (elapsed.inMinutes >= 1) return '${elapsed.inMinutes}m';
  return 'now';
}
