import 'package:material_ui/material_ui.dart';

import '../protocol/models.dart';

class ToolChip extends StatelessWidget {
  const ToolChip({super.key, required this.item});
  final ChatItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = switch (item.tool?.status) {
      ToolStatus.running => const SizedBox.square(
        dimension: 12,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      ToolStatus.ok => Icon(
        Icons.check,
        size: 16,
        color: colors.onSurfaceVariant,
      ),
      ToolStatus.error => Icon(Icons.close, size: 16, color: colors.error),
      null => Icon(
        Icons.build_outlined,
        size: 16,
        color: colors.onSurfaceVariant,
      ),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        avatar: icon,
        label: Text(
          item.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: colors.onSurface.withAlpha(195),
          ),
        ),
      ),
    );
  }
}
