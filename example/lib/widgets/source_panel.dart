import 'package:example/widgets/code_view.dart';
import 'package:fhir_r4/fhir_r4.dart' show Questionnaire;
import 'package:flutter/material.dart';

/// Shows how a demo is made: its Flutter code and its FHIR definition.
class SourcePanel extends StatelessWidget {
  const SourcePanel({
    super.key,
    required this.code,
    required this.questionnaire,
  });

  final String code;
  final Questionnaire questionnaire;

  static Future<void> showSheet(BuildContext context, SourcePanel panel) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 720),
        builder: (_) => FractionallySizedBox(heightFactor: 0.85, child: panel),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [Tab(text: 'Flutter code'), Tab(text: 'Questionnaire')],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: CodeView(code),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: CodeView.json(questionnaire.toJson()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Code of a renderer that is configured with the given [arguments].
String rendererSnippet(String renderer, Map<String, String> arguments) => '''
// Load the JSON from your FHIR server.
final controller = RendererQuestionnaireController(
  questionnaire: Questionnaire.fromJson(json),
);

$renderer(
  rendererController: controller,
${[for (final MapEntry(:key, :value) in arguments.entries) '  $key: $value,\n'].join()});

// Collect the answers.
final response =
    controller.generateQuestionnaireResponse();''';

/// Code of a list renderer that customizes one item type with [builder].
String builderSnippet(String builder, List<String> parameters, String child) =>
    rendererSnippet('QuestionnaireListViewRenderer', {
      builder: '''
(
    index,
    isLastItem,
${[for (final parameter in parameters) '    $parameter,\n'].join()}  ) {
    return $child;
  }''',
    });
