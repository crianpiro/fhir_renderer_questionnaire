import 'package:example/data/questionnaire_editor.dart';
import 'package:example/widgets/code_view.dart';
import 'package:example/widgets/status_banner.dart';
import 'package:flutter/material.dart';

/// Shows how a demo is made: its Flutter code and its FHIR
/// definition, which can be edited.
class SourcePanel extends StatelessWidget {
  const SourcePanel({super.key, required this.code, required this.editor});

  final String code;
  final QuestionnaireEditor editor;

  static Future<void> showSheet(BuildContext context, SourcePanel panel) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 720),
        builder:
            (context) => Padding(
              // Keeps the editor above the keyboard.
              padding: MediaQuery.viewInsetsOf(context),
              child: FractionallySizedBox(heightFactor: 0.85, child: panel),
            ),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Flutter code'),
              Tab(text: 'Edit FHIR Definition'),
            ],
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
                  child: _QuestionnaireTab(editor: editor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionnaireTab extends StatelessWidget {
  const _QuestionnaireTab({required this.editor});

  final QuestionnaireEditor editor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ListenableBuilder(
          listenable: editor,
          builder:
              (context, _) => Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: StatusBanner(
                      tone:
                          editor.error == null
                              ? StatusTone.info
                              : StatusTone.warning,
                      message:
                          editor.error ??
                          'Edits show up in the form and clear its answers.',
                    ),
                  ),
                  if (editor.isModified)
                    TextButton(
                      onPressed: editor.reset,
                      child: const Text('Reset'),
                    ),
                ],
              ),
        ),
        Expanded(child: CodeEditor(controller: editor.textController)),
      ],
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
