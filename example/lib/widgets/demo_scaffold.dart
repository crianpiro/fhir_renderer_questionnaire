import 'package:example/theme/app_theme.dart';
import 'package:example/widgets/response_sheet.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Shared chrome of every demo: app bar, optional [header], a width-limited
/// form and a bottom [actions] bar.
class DemoScaffold extends StatelessWidget {
  const DemoScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
    this.subtitle,
    this.header,
  });

  final String title;
  final String? subtitle;
  final Widget? header;
  final Widget body;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            if (subtitle != null)
              Text(
                subtitle!,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (header != null)
            _Bar(border: const Border(bottom: BorderSide()), child: header!),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.formMaxWidth,
                ),
                child: body,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _Bar(
        border: const Border(top: BorderSide()),
        child: SafeArea(top: false, child: actions),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.border, required this.child});

  final Border border;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    BorderSide tint(BorderSide side) =>
        side == BorderSide.none
            ? side
            : side.copyWith(color: colorScheme.outlineVariant);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: tint(border.top), bottom: tint(border.bottom)),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.formMaxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Primary action that generates the response and presents it.
class ReviewResponseButton extends StatelessWidget {
  const ReviewResponseButton({super.key, required this.controller});

  final RendererQuestionnaireController controller;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () {
        FocusScope.of(context).unfocus();
        showResponseSheet(
          context,
          questionnaire: controller.questionnaire,
          response: controller.generateQuestionnaireResponse(),
        );
      },
      child: const Text('Review response'),
    );
  }
}

/// Demo of a single renderer that owns its controller.
class QuestionnaireDemo extends StatefulWidget {
  const QuestionnaireDemo({
    super.key,
    required this.title,
    required this.subtitle,
    required this.questionnaire,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final Questionnaire questionnaire;
  final Widget Function(
    BuildContext context,
    RendererQuestionnaireController controller,
  )
  builder;

  @override
  State<QuestionnaireDemo> createState() => _QuestionnaireDemoState();
}

class _QuestionnaireDemoState extends State<QuestionnaireDemo> {
  late final RendererQuestionnaireController _controller =
      RendererQuestionnaireController(questionnaire: widget.questionnaire);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: widget.title,
      subtitle: widget.subtitle,
      body: widget.builder(context, _controller),
      actions: SizedBox(
        width: double.infinity,
        child: ReviewResponseButton(controller: _controller),
      ),
    );
  }
}
