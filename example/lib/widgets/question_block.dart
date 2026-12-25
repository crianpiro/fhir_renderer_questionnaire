import 'package:example/widgets/status_banner.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:flutter/material.dart';

/// Consistent spacing and labelling for questions drawn by custom builders.
class QuestionBlock extends StatelessWidget {
  const QuestionBlock({super.key, required this.item, required this.child});

  final QuestionnaireItem item;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRequired = item.required_?.valueBoolean ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: item.text?.valueString ?? '',
              children: [
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    semanticsLabel: ' required',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
            ),
            // Same emphasis as the labels of the package's default items.
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// Replaces a `display` item with a [StatusBanner].
class DisplayBanner extends StatelessWidget {
  const DisplayBanner({super.key, required this.item});

  final QuestionnaireItem item;

  @override
  Widget build(BuildContext context) {
    final text = item.text?.valueString ?? '';
    final isWarning = RegExp(
      'warning|alert|important',
      caseSensitive: false,
    ).hasMatch('$text ${item.linkId.valueString}');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: StatusBanner(
        tone: isWarning ? StatusTone.warning : StatusTone.info,
        message: text,
      ),
    );
  }
}
