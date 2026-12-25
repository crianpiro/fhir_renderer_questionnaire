import 'package:flutter/material.dart';

/// Keeps a page still when a questionnaire that is embedded in it moves a
/// focused question to the top.
///
/// The renderers do so with [Scrollable.ensureVisible], which also affects the
/// scroll views around them. Requests of the framework, such as those of the
/// keyboard navigation, use another alignment policy and are still followed.
class SteadyScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SteadyScrollPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SteadyScrollPosition extends ScrollPositionWithSingleContext {
  _SteadyScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  @override
  Future<void> ensureVisible(
    RenderObject object, {
    double alignment = 0.0,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
    ScrollPositionAlignmentPolicy alignmentPolicy =
        ScrollPositionAlignmentPolicy.explicit,
    RenderObject? targetRenderObject,
  }) async {
    if (alignmentPolicy == ScrollPositionAlignmentPolicy.explicit) return;
    await super.ensureVisible(
      object,
      alignment: alignment,
      duration: duration,
      curve: curve,
      alignmentPolicy: alignmentPolicy,
      targetRenderObject: targetRenderObject,
    );
  }
}
