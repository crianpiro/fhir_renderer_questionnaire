import 'package:flutter/material.dart';

import '../questionnaire_styles.dart';

class BaseDecorator extends StatelessWidget {
  final bool roundBottomBorder;
  final bool useNotImplementedStyle;
  final String? title;

  /// Whether to append a `*` marker to the [title].
  final bool isRequired;
  final Widget? child;
  final List<Widget>? children;
  const BaseDecorator({
    required this.title,
    required this.roundBottomBorder,
    this.child,
    this.isRequired = false,
    this.useNotImplementedStyle = false,
    this.children,
    super.key,
  });

  /// Space around a question, shared by box and sliver items so that all the
  /// titles align.
  static const EdgeInsets contentPadding =
      EdgeInsets.symmetric(horizontal: 16, vertical: 8);

  /// Builds the [title], followed by a `*` when [isRequired] is true.
  Widget buildTitle(BuildContext context) {
    final theme = Theme.of(context);
    final style = useNotImplementedStyle
        ? QuestionnaireStyles.itemTitleStyle(context)
            ?.copyWith(color: theme.colorScheme.onErrorContainer)
        : QuestionnaireStyles.itemTitleStyle(context);

    if (!isRequired) return Text(title ?? "", style: style);

    return Text.rich(
      TextSpan(
        text: title ?? "",
        children: [
          TextSpan(
            text: " *",
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
      ),
      style: style,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasContent = child != null || (children?.isNotEmpty ?? false);
    return Container(
      padding: contentPadding,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: useNotImplementedStyle
            ? Theme.of(context).colorScheme.errorContainer
            : null,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(
              roundBottomBorder ? QuestionnaireStyles.cornerRadius : 0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTitle(context),
          if (hasContent) const SizedBox(height: 6),
          if (child != null) child!,
          if (children != null) ...children!,
        ],
      ),
    );
  }
}
