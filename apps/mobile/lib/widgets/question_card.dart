import 'package:material_ui/material_ui.dart';

import '../protocol/models.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.enabled,
    required this.answer,
  });
  final Question question;
  final bool enabled;
  final ValueChanged<AnswerValue> answer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answerable =
        question.answerable && question.kind != QuestionKind.view;
    final Widget fields;
    if (!answerable) {
      fields = const Text('Answer in the terminal');
    } else {
      fields = switch (question.kind) {
        QuestionKind.confirm => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (question.message case final message?) Text(message),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: enabled
                      ? () => answer(const AnswerBool(true))
                      : null,
                  child: const Text('Yes'),
                ),
                OutlinedButton(
                  onPressed: enabled
                      ? () => answer(const AnswerBool(false))
                      : null,
                  child: const Text('No'),
                ),
              ],
            ),
          ],
        ),
        QuestionKind.select => _options(),
        QuestionKind.input => _AnswerInput(
          placeholder: question.placeholder,
          enabled: enabled,
          onAnswer: (value) => answer(AnswerText(value)),
        ),
        QuestionKind.questionnaire => _Questionnaire(
          items: question.items ?? const [],
          enabled: enabled,
          onAnswer: answer,
        ),
        QuestionKind.view => const Text('Answer in the terminal'),
      };
    }

    final colors = theme.colorScheme;
    return Card(
      color: Color.alphaBlend(colors.primary.withAlpha(20), colors.surface),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.primary.withAlpha(100)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(question.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            fields,
            if (answerable)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: enabled
                      ? () => answer(const AnswerCancel())
                      : null,
                  child: const Text('Cancel'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _options() => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: 240),
    child: ListView(
      shrinkWrap: true,
      primary: false,
      children: [
        for (final option in question.options ?? const <String>[])
          OutlinedButton(
            onPressed: enabled ? () => answer(AnswerText(option)) : null,
            child: Text(option),
          ),
      ],
    ),
  );
}

class _AnswerInput extends StatefulWidget {
  const _AnswerInput({
    required this.placeholder,
    required this.enabled,
    required this.onAnswer,
  });
  final String? placeholder;
  final bool enabled;
  final ValueChanged<String> onAnswer;

  @override
  State<_AnswerInput> createState() => _AnswerInputState();
}

class _AnswerInputState extends State<_AnswerInput> {
  final _text = TextEditingController();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: _text,
          enabled: widget.enabled,
          onSubmitted: (value) {
            if (widget.enabled) widget.onAnswer(value);
          },
          decoration: InputDecoration(
            hintText: widget.placeholder ?? 'Your answer',
          ),
        ),
      ),
      IconButton(
        tooltip: 'Send answer',
        onPressed: widget.enabled ? () => widget.onAnswer(_text.text) : null,
        icon: const Icon(Icons.send),
      ),
    ],
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}

class _Questionnaire extends StatefulWidget {
  const _Questionnaire({
    required this.items,
    required this.enabled,
    required this.onAnswer,
  });
  final List<QuestionnaireItem> items;
  final bool enabled;
  final ValueChanged<AnswerValue> onAnswer;

  @override
  State<_Questionnaire> createState() => _QuestionnaireState();
}

class _QuestionnaireState extends State<_Questionnaire> {
  final _other = TextEditingController();
  final _answers = <AnswerSelection>[];
  QuestionOption? _selection;

  @override
  Widget build(BuildContext context) {
    if (_answers.length >= widget.items.length) {
      return const Text('Answer in the terminal');
    }
    final item = widget.items[_answers.length];
    final last = _answers.length + 1 == widget.items.length;
    final custom = _other.text.trim();
    final selected = _selection;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_answers.length + 1} of ${widget.items.length} · ${item.label}',
        ),
        Text(item.prompt),
        for (final option in item.options)
          ChoiceChip(
            label: Text(option.label),
            selected: option == _selection,
            onSelected: widget.enabled
                ? (selected) => setState(() {
                    _selection = selected ? option : null;
                    _other.clear();
                  })
                : null,
          ),
        if (item.allowOther)
          TextField(
            controller: _other,
            enabled: widget.enabled,
            decoration: const InputDecoration(hintText: 'Other…'),
            onChanged: (_) => setState(() => _selection = null),
          ),
        FilledButton(
          onPressed: widget.enabled && (selected != null || custom.isNotEmpty)
              ? () {
                  final response = AnswerSelection(
                    id: item.id,
                    value: selected?.value ?? custom,
                    label: selected?.label ?? custom,
                  );
                  if (last) {
                    widget.onAnswer(AnswerItems([..._answers, response]));
                  } else {
                    setState(() {
                      _answers.add(response);
                      _selection = null;
                      _other.clear();
                    });
                  }
                }
              : null,
          child: Text(last ? 'Submit' : 'Next'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }
}
