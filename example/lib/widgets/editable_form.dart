import 'package:example/data/questionnaire_editor.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Owns the [editor] of a questionnaire and the [controller] of its form, which
/// starts over when the questionnaire is edited.
mixin EditableForm<T extends StatefulWidget> on State<T> {
  Questionnaire get initialQuestionnaire;

  bool get forceReadOnly => false;

  late final editor = QuestionnaireEditor(
    initialQuestionnaire,
    onChanged: _onQuestionnaireChanged,
  );

  late RendererQuestionnaireController controller = _createController();

  RendererQuestionnaireController _createController({
    QuestionnaireResponse? response,
    double offset = 0,
    int page = 0,
    int initialGroup = 0,
  }) => RendererQuestionnaireController(
    questionnaire: editor.questionnaire,
    initialQuestionnaireResponse: response,
    forceReadOnlyView: forceReadOnly,
    listViewScrollController: ScrollController(initialScrollOffset: offset),
    pageViewController: PageController(initialPage: page),
    sliversInitialIndex: initialGroup,
  );

  /// Shows the edited question where it was before.
  void _onQuestionnaireChanged() {
    final scroll = controller.listViewScrollController!;
    final pages = controller.pageViewController!;
    replaceController(
      _createController(
        offset: scroll.hasClients ? scroll.offset : 0,
        page: pages.hasClients ? pages.page?.round() ?? 0 : 0,
        // There is no such group, the renderer would scroll to it.
        initialGroup: 1 << 30,
      ),
    );
  }

  /// Starts the form over with the given answers.
  void restartForm(QuestionnaireResponse response) =>
      replaceController(_createController(response: response));

  void replaceController(RendererQuestionnaireController next) {
    final previous = controller;
    setState(() => controller = next);
    // The outgoing renderer still uses its controller until it is unmounted.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _disposeController(previous),
    );
  }

  void _disposeController(RendererQuestionnaireController controller) {
    controller.listViewScrollController?.dispose();
    controller.pageViewController?.dispose();
    controller.dispose();
  }

  @override
  void dispose() {
    editor.dispose();
    _disposeController(controller);
    super.dispose();
  }
}
