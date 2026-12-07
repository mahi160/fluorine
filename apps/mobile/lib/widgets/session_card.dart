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
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurface.withAlpha(186),
    );
    final waiting = session.status == SessionStatus.waiting;
    final radius = BorderRadius.circular(waiting ? 14 : 0);
    final warning = themeColor(palette.warning, fallbackTheme.warning);
    return Card(
      color: waiting
          ? Color.alphaBlend(warning.withAlpha(22), colors.surface)
          : colors.surface,
      margin: waiting ? const EdgeInsets.only(bottom: 8) : EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: waiting
            ? BorderSide(color: warning.withAlpha(100))
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: waiting ? 14 : 0,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.project,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SessionStatusChip(status: session.status, palette: palette),
                ],
              ),
              Text(
                session.tmux?.label ?? 'No tmux',
                style: secondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (session.lastLine.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    session.lastLine,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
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
                  const SizedBox(width: 8),
                  Text(_age(session.updatedAt), style: secondary),
                ],
              ),
              if (!waiting) const Divider(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class SessionStatusChip extends StatelessWidget {
  const SessionStatusChip({
    super.key,
    required this.status,
    required this.palette,
  });
  final SessionStatus status;
  final FluorineTheme palette;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, color) = switch (status) {
      SessionStatus.idle => ('Idle', colors.onSurfaceVariant),
      SessionStatus.working => ('Working', colors.primary),
      SessionStatus.waiting => (
        'Needs you',
        themeColor(palette.warning, fallbackTheme.warning),
      ),
      SessionStatus.error => ('Error', colors.error),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: status == SessionStatus.idle ? colors.onSurface : color,
          ),
        ),
      ],
    );
  }
}

String _age(int updatedAt) {
  final elapsed = DateTime.now().difference(
    DateTime.fromMillisecondsSinceEpoch(updatedAt),
  );
  if (elapsed.inDays >= 1) return '${elapsed.inDays}d ago';
  if (elapsed.inHours >= 1) return '${elapsed.inHours}h ago';
  if (elapsed.inMinutes >= 1) return '${elapsed.inMinutes}m ago';
  return 'now';
}
