import 'package:example/widgets/code_view.dart';
import 'package:example/widgets/status_banner.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Presents a generated [response] as a readable summary and as FHIR JSON.
Future<void> showResponseSheet(
  BuildContext context, {
  required Questionnaire questionnaire,
  required QuestionnaireResponse response,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 720),
    builder:
        (context) => FractionallySizedBox(
          heightFactor: 0.9,
          child: _ResponseSheet(
            questionnaire: questionnaire,
            response: response,
          ),
        ),
  );
}

/// One line of the summary: either a group heading or a question.
typedef _Entry = ({QuestionnaireItem item, List<String> answers});

class _ResponseSheet extends StatelessWidget {
  const _ResponseSheet({required this.questionnaire, required this.response});

  final Questionnaire questionnaire;
  final QuestionnaireResponse response;

  /// Flattens the enabled items, in questionnaire order.
  Iterable<_Entry> _entries(List<QuestionnaireItem>? items) sync* {
    for (final item in items ?? const <QuestionnaireItem>[]) {
      if (item.type == QuestionnaireItemType.display_ ||
          !FhirRendererQuestionnaireUtils.isQuestionnaireItemEnabled(
            response,
            item,
          )) {
        continue;
      }
      final responseItem =
          FhirRendererQuestionnaireResponseUtils.findIsolatedItem(
            response,
            item.linkId.valueString,
          );
      yield (
        item: item,
        answers: [
          for (final answer in responseItem?.answer ?? const [])
            _describe(answer.valueX),
        ],
      );
      yield* _entries(item.item);
    }
  }

  static String _describe(Object? value) => switch (value) {
    FhirBoolean(:final valueBoolean) => valueBoolean == true ? 'Yes' : 'No',
    Coding(:final display, :final code) =>
      display?.valueString ?? code?.valueString ?? '',
    Attachment(:final title) => title?.valueString ?? 'Attachment',
    Reference(:final display, :final reference) =>
      display?.valueString ?? reference?.valueString ?? '',
    Quantity(:final value, :final unit) => [
      value?.valueString,
      unit?.valueString,
    ].nonNulls.join(' '),
    PrimitiveType(:final valueString) => valueString ?? '',
    _ => '$value',
  };

  static bool _isRequired(QuestionnaireItem item) =>
      item.required_?.valueBoolean ?? false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = _entries(questionnaire.item).toList();
    final questions = entries.where(
      (e) => e.item.type != QuestionnaireItemType.group,
    );
    final answered = questions.where((e) => e.answers.isNotEmpty).length;
    final missing =
        questions.where((e) => _isRequired(e.item) && e.answers.isEmpty).length;

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your response',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: StatusBanner(
              tone: missing == 0 ? StatusTone.success : StatusTone.warning,
              title:
                  missing == 0
                      ? 'All set! Every required question is answered'
                      : missing == 1
                      ? 'Almost there: 1 required answer is missing'
                      : 'Almost there: $missing required answers are missing',
              message: '$answered of ${questions.length} questions answered',
            ),
          ),
          const SizedBox(height: 8),
          const TabBar(tabs: [Tab(text: 'Summary'), Tab(text: 'FHIR JSON')]),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [for (final entry in entries) _SummaryRow(entry)],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: CodeView.json(response.toJson()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.entry);

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final label = entry.item.text?.valueString ?? '';

    if (entry.item.type == QuestionnaireItemType.group) {
      return Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 4),
        child: Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
          ),
        ),
      );
    }

    final isMissing =
        entry.answers.isEmpty && _ResponseSheet._isRequired(entry.item);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              entry.answers.isNotEmpty
                  ? entry.answers.join(', ')
                  : isMissing
                  ? 'Required'
                  : 'Not answered',
              style: TextStyle(
                color:
                    isMissing
                        ? colorScheme.error
                        : entry.answers.isEmpty
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                fontWeight:
                    isMissing || entry.answers.isNotEmpty
                        ? FontWeight.w600
                        : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
