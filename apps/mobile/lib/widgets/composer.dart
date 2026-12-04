import 'package:material_ui/material_ui.dart';

import '../protocol/messages.dart';

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.connected,
    required this.working,
    required this.send,
    required this.stop,
  });
  final bool connected;
  final bool working;
  final void Function(String, DeliverAs?) send;
  final VoidCallback stop;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _text = TextEditingController();
  DeliverAs _mode = DeliverAs.followUp;

  @override
  void didUpdateWidget(Composer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.working) _mode = DeliverAs.followUp;
  }

  void _send() {
    final text = _text.text.trim();
    if (!widget.connected || text.isEmpty || text.length > 20000) return;
    widget.send(text, widget.working ? _mode : null);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (widget.working)
              SegmentedButton<DeliverAs>(
                segments: const [
                  ButtonSegment(value: DeliverAs.steer, label: Text('Steer')),
                  ButtonSegment(
                    value: DeliverAs.followUp,
                    label: Text('Follow-up'),
                  ),
                ],
                showSelectedIcon: false,
                selected: {_mode},
                onSelectionChanged: widget.connected
                    ? (value) => setState(() => _mode = value.single)
                    : null,
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    enabled: widget.connected,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 20000,
                    decoration: InputDecoration(
                      hintText: widget.connected
                          ? 'Message pi'
                          : 'Disconnected',
                      counterText: '',
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: _text,
                  builder: (_, _) => IconButton(
                    tooltip: 'Send prompt',
                    icon: const Icon(Icons.send),
                    onPressed:
                        widget.connected &&
                            _text.text.trim().isNotEmpty &&
                            _text.text.length <= 20000
                        ? _send
                        : null,
                  ),
                ),
                if (widget.working)
                  IconButton(
                    tooltip: 'Stop run',
                    color: error,
                    icon: const Icon(Icons.stop_circle_outlined),
                    onPressed: widget.connected ? widget.stop : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}
