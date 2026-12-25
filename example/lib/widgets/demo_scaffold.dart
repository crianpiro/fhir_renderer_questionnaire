import 'package:example/theme/app_theme.dart';
import 'package:example/widgets/response_sheet.dart';
import 'package:example/widgets/source_panel.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Shared layout of every demo: the form with its [actions] and, next to it on
/// wide screens or in a sheet on small ones, the [source] behind it.
class DemoScaffold extends StatelessWidget {
  const DemoScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
    required this.source,
    this.subtitle,
    this.header,
  });

  static const double _sourceBreakpoint = 1120;

  final String title;
  final String? subtitle;
  final Widget? header;
  final Widget body;
  final Widget actions;
  final SourcePanel source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showSource = MediaQuery.sizeOf(context).width >= _sourceBreakpoint;
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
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
        actions: [
          if (!showSource)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton.filledTonal(
                onPressed: () => SourcePanel.showSheet(context, source),
                tooltip: 'View code',
                icon: const Icon(Icons.code_rounded),
              ),
            ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                if (header != null) _FormWidth(child: header!),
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
                // Leaves the space to the form while the keyboard is open.
                if (!isTyping)
                  SafeArea(top: false, child: _FormWidth(child: actions)),
              ],
            ),
          ),
          if (showSource)
            Container(
              width: 500,
              margin: const EdgeInsets.fromLTRB(4, 4, 20, 20),
              child: Card(child: source),
            ),
        ],
      ),
    );
  }
}

class _FormWidth extends StatelessWidget {
  const _FormWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: AppTheme.formMaxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: child,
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
    required this.code,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final Questionnaire questionnaire;
  final String code;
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
      source: SourcePanel(
        code: widget.code,
        questionnaire: widget.questionnaire,
      ),
      body: widget.builder(context, _controller),
      actions: SizedBox(
        width: double.infinity,
        child: ReviewResponseButton(controller: _controller),
      ),
    );
  }
}
