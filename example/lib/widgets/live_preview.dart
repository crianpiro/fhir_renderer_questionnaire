import 'package:example/widgets/code_view.dart';
import 'package:example/widgets/question_block.dart';
import 'package:example/widgets/segmented_choice.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

enum _View {
  form('Form'),
  definition('Definition'),
  response('Response');

  const _View(this.label);

  final String label;
}

/// Small working form, next to the FHIR resources it reads and writes.
class LivePreview extends StatefulWidget {
  const LivePreview({super.key});

  @override
  State<LivePreview> createState() => _LivePreviewState();
}

class _LivePreviewState extends State<LivePreview> {
  final _scrollController = ScrollController();
  late final _controller = RendererQuestionnaireController(
    questionnaire: Questionnaire.fromJson(_checkIn),
    listViewScrollController: _scrollController,
  );

  _View _view = _View.form;
  QuestionnaireResponse? _response;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _show(_View view) {
    FocusScope.of(context).unfocus();
    setState(() {
      _view = view;
      if (view == _View.response) {
        _response = _controller.generateQuestionnaireResponse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 12,
      shadowColor: const Color(0x331D2B36),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<_View>(
              showSelectedIcon: false,
              segments: [
                for (final view in _View.values)
                  ButtonSegment(value: view, label: Text(view.label)),
              ],
              selected: {_view},
              onSelectionChanged: (selected) => _show(selected.first),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 420,
              // Keeps the form alive while its resources are shown.
              child: IndexedStack(
                sizing: StackFit.expand,
                index: _view.index,
                children: [
                  _buildForm(),
                  CodeView.json(_checkIn),
                  if (_response case final response?)
                    CodeView.json(response.toJson())
                  else
                    const SizedBox(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return QuestionnaireListViewRenderer(
      rendererController: _controller,
      displayItemBuilder:
          (index, isLastItem, item) => DisplayBanner(item: item),
      choiceItemBuilder:
          (index, isLastItem, response, item, onSelected) => QuestionBlock(
            item: item,
            child: SegmentedChoice<QuestionnaireAnswerOption>(
              values: item.answerOption!,
              selectedValue: selectedOption(item, response),
              enabled: true,
              minSegmentWidth: 80,
              valueNameResolver:
                  (option) => option.valueCoding?.display?.valueString ?? '',
              onSelectedValueChanged: onSelected,
            ),
          ),
    );
  }
}

const Map<String, dynamic> _checkIn = {
  'resourceType': 'Questionnaire',
  'id': 'quick-check-in',
  'status': 'active',
  'title': 'Quick check-in',
  'item': [
    {'linkId': 'name', 'type': 'string', 'text': 'What should we call you?'},
    {
      'linkId': 'mood',
      'type': 'choice',
      'text': 'How are you feeling today?',
      'answerOption': [
        {
          'valueCoding': {'code': 'great', 'display': 'Great'},
        },
        {
          'valueCoding': {'code': 'okay', 'display': 'Okay'},
        },
        {
          'valueCoding': {'code': 'unwell', 'display': 'Unwell'},
        },
      ],
    },
    {'linkId': 'symptoms', 'type': 'boolean', 'text': 'Any symptoms to share?'},
    {
      'linkId': 'symptoms-detail',
      'type': 'string',
      'text': 'Tell us a bit more',
      'enableWhen': [
        {'question': 'symptoms', 'operator': '=', 'answerBoolean': true},
      ],
    },
    {
      'linkId': 'tip',
      'type': 'display',
      'text': 'Answer Yes to see a follow-up question appear.',
    },
  ],
};
