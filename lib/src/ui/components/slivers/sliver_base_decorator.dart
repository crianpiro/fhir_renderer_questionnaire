import 'package:flutter/material.dart';

import '../boxes/base_decorator.dart';

final class SliverBaseDecorator extends BaseDecorator {
  const SliverBaseDecorator({
    required super.title,
    required super.roundBottomBorder,
    super.child,
    super.isRequired,
    super.children,
    super.useNotImplementedStyle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: useNotImplementedStyle
            ? Theme.of(context).colorScheme.errorContainer
            : null,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(roundBottomBorder ? 7 : 0),
        ),
      ),
      sliver: SliverPadding(
        padding: BaseDecorator.contentPadding,
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: buildTitle(context),
            ),
            if (child != null) child!,
            if (children != null) ...children!,
          ],
        ),
      ),
    );
  }
}
