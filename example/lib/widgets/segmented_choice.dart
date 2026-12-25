import 'package:fhir_r4/fhir_r4.dart';
import 'package:flutter/material.dart';

final class SegmentedChoice<T extends Object> extends StatelessWidget {
  final List<T> values;
  final T? selectedValue;
  final bool enabled;
  final String Function(T value) valueNameResolver;
  final void Function(T value) onSelectedValueChanged;

  /// Narrowest a segment can be before the options are stacked vertically.
  final double minSegmentWidth;

  SegmentedChoice({
    required this.values,
    required this.enabled,
    required this.selectedValue,
    required this.valueNameResolver,
    required this.onSelectedValueChanged,
    this.minSegmentWidth = 120,
    super.key,
  }) : assert(values.isNotEmpty, "The option values can't be empty");

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth / values.length < minSegmentWidth;

        return SizedBox(
          width: double.infinity,
          child: SegmentedButton<T>(
            direction: stacked ? Axis.vertical : Axis.horizontal,
            emptySelectionAllowed: true,
            segments:
                values
                    .map(
                      (entry) => ButtonSegment<T>(
                        value: entry,
                        enabled: enabled,
                        label: Text(
                          valueNameResolver(entry),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                    .toList(),
            selected: selectedValue != null ? {selectedValue!} : {},
            onSelectionChanged: (newSelection) {
              if (newSelection.isNotEmpty) {
                onSelectedValueChanged(newSelection.first);
              }
            },
          ),
        );
      },
    );
  }
}

/// Option of [item] that is the current answer in [response], if any.
QuestionnaireAnswerOption? selectedOption(
  QuestionnaireItem item,
  QuestionnaireResponseItem? response,
) {
  final code = response?.answer?.firstOrNull?.valueCoding?.code?.valueString;
  if (code == null) return null;
  return item.answerOption
      ?.where((option) => option.valueCoding?.code?.valueString == code)
      .firstOrNull;
}
