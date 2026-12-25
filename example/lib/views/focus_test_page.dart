import 'package:example/data/focus_enable_test_mock.dart';
import 'package:example/widgets/demo_scaffold.dart';
import 'package:example/widgets/question_block.dart';
import 'package:example/widgets/source_panel.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Test page for verifying focus retention and enableWhen behavior
/// in QuestionnaireSliversViewRenderer
class FocusTestPage extends StatelessWidget {
  const FocusTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Focus & EnableWhen',
      code: rendererSnippet('QuestionnaireSliversViewRenderer', {
        'fieldItemBuilder': '(...) => SliverToBoxAdapter(child: ...)',
      }),
      subtitle: 'Slivers renderer with a custom fieldItemBuilder',
      questionnaire: focusAndEnableWhenTest,
      builder:
          (context, controller) => QuestionnaireSliversViewRenderer(
            rendererController: controller,
            fieldItemBuilder: (
              index,
              isLastItem,
              fieldController,
              selectedResponse,
              questionnaireItem,
              onAnswerChanged,
            ) {
              return SliverToBoxAdapter(
                child: QuestionBlock(
                  item: questionnaireItem,
                  child: TextField(
                    controller: fieldController,
                    onChanged: onAnswerChanged,
                    keyboardType: TextInputType.multiline,
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: 'Enter text...',
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }
}
