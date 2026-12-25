import 'package:flutter/material.dart';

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
      EdgeInsets.symmetric(horizontal: 16, vertical: 5);

  /// Builds the [title], followed by a `*` when [isRequired] is true.
  Widget buildTitle(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium?.copyWith(
      color: useNotImplementedStyle
          ? theme.colorScheme.onErrorContainer
          : theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );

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
    return Container(
      padding: contentPadding,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: useNotImplementedStyle
            ? Theme.of(context).colorScheme.errorContainer
            : null,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(roundBottomBorder ? 7 : 0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTitle(context),
          if (child != null) child!,
          if (children != null) ...children!,
        ],
      ),
    );
  }
}
