import 'package:example/theme/app_theme.dart';
import 'package:example/widgets/question_block.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:flutter/material.dart';

/// `date`, `time` and `dateTime` question that looks like a text field and
/// opens the Material pickers.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.item,
    required this.selectedResponse,
    required this.onAnswerChanged,
  });

  final QuestionnaireItem item;
  final QuestionnaireResponseItem? selectedResponse;
  final Function(QuestionnaireResponseAnswer answer) onAnswerChanged;

  @override
  Widget build(BuildContext context) {
    final type = item.type;
    final selected = selectedResponse?.answer?.firstOrNull;
    final value = _format(context, selected);

    return QuestionBlock(
      item: item,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        onTap: () async {
          final answer = await _pick(context, type, selected);
          if (answer != null) onAnswerChanged(answer);
        },
        child: InputDecorator(
          isEmpty: value == null,
          decoration: InputDecoration(
            hintText: switch (type) {
              QuestionnaireItemType.date => 'Select a date',
              QuestionnaireItemType.time => 'Select a time',
              _ => 'Select a date and time',
            },
            suffixIcon: Icon(
              type == QuestionnaireItemType.time
                  ? Icons.schedule
                  : Icons.calendar_today_outlined,
              size: 20,
            ),
          ),
          child: value == null ? null : Text(value),
        ),
      ),
    );
  }

  static String? _format(
    BuildContext context,
    QuestionnaireResponseAnswer? answer,
  ) {
    final localizations = MaterialLocalizations.of(context);
    final date = answer?.valueDate?.valueDateTime;
    if (date != null) return localizations.formatShortDate(date);

    final dateTime = answer?.valueDateTime?.valueDateTime;
    if (dateTime != null) {
      final time = TimeOfDay.fromDateTime(dateTime);
      return '${localizations.formatShortDate(dateTime)}, '
          '${localizations.formatTimeOfDay(time)}';
    }
    return answer?.valueTime?.valueString;
  }

  static Future<QuestionnaireResponseAnswer?> _pick(
    BuildContext context,
    QuestionnaireItemType type,
    QuestionnaireResponseAnswer? selected,
  ) async {
    final current =
        selected?.valueDate?.valueDateTime ??
        selected?.valueDateTime?.valueDateTime;
    DateTime? date;
    if (type != QuestionnaireItemType.time) {
      date = await showDatePicker(
        context: context,
        initialDate: current ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );
      if (date == null || !context.mounted) return null;
      if (type == QuestionnaireItemType.date) {
        return QuestionnaireResponseAnswer(valueX: FhirDate.fromDateTime(date));
      }
    }

    final time = await showTimePicker(
      context: context,
      initialTime:
          current == null ? TimeOfDay.now() : TimeOfDay.fromDateTime(current),
    );
    if (time == null) return null;
    if (date == null) {
      return QuestionnaireResponseAnswer(
        valueX: FhirTime.fromUnits(hour: time.hour, minute: time.minute),
      );
    }
    return QuestionnaireResponseAnswer(
      valueX: FhirDateTime.fromDateTime(
        DateTime(date.year, date.month, date.day, time.hour, time.minute),
      ),
    );
  }
}
