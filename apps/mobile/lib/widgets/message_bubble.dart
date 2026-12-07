import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../protocol/models.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.item});
  final ChatItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    if (item.role == ChatRole.notice) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          item.text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurface.withAlpha(195),
          ),
        ),
      );
    }
    if (item.role == ChatRole.user) {
      return Align(
        alignment: Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: .86,
          alignment: Alignment.centerRight,
          child: Align(
            alignment: Alignment.centerRight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.alphaBlend(
                  colors.primary.withAlpha(28),
                  colors.surfaceContainer,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: SelectableText(item.text),
              ),
            ),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: MarkdownBody(
        data: item.text,
        styleSheet: MarkdownStyleSheet(
          p: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurface,
            height: 1.5,
          ),
          h1: theme.textTheme.headlineSmall?.copyWith(color: colors.onSurface),
          h2: theme.textTheme.titleLarge?.copyWith(color: colors.onSurface),
          h3: theme.textTheme.titleMedium?.copyWith(color: colors.onSurface),
          listBullet: TextStyle(color: colors.onSurface),
          blockquote: TextStyle(color: colors.onSurface),
          a: TextStyle(color: colors.primary),
          code: TextStyle(fontFamily: 'monospace', color: colors.onSurface),
          codeblockDecoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        imageBuilder: (_, title, alt) => Text(alt ?? title ?? 'Image'),
      ),
    );
  }
}
