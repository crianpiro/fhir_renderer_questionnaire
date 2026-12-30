# FHIR Renderer Questionnaire

![Static Badge](https://img.shields.io/badge/License-BSD_3_Clause-green) ![Pub Version](https://img.shields.io/pub/v/fhir_renderer_questionnaire?color=blue) ![GitHub Issues or Pull Requests](https://img.shields.io/github/issues/crianpiro/fhir_renderer_questionnaire?label=bug)

Turn a [FHIR® R4 Questionnaire](https://hl7.org/fhir/R4/questionnaire.html) into a ready-to-use Flutter form, and get a `QuestionnaireResponse` with the answers.

<div align="center">

<img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/live_editor_example.gif" alt="A FHIR Questionnaire edited as JSON, with the form following every change" width="760"/>

**[▶️ Try the live demo](https://crianpiro.github.io/fhir_renderer_questionnaire/)**: fill in real forms, or edit their JSON and watch the form change.

</div>

## 🔆 Why fhir_renderer_questionnaire?

- **🚀 Rapid development:** the UI is generated from the questionnaire, there are no forms to build by hand.
- **🤸 Three layouts:** a list, one page per step, or slivers for advanced scrolling.
- **🎨 Customization:** the default widgets follow your app's theme, and each one can be replaced with your own.
- **⚙️ Behavior handling:** `enableWhen`, `required`, validation and exclusive options work out of the box.
- **📝 Automatic response:** the answers are collected into a `QuestionnaireResponse`, and you know what is still missing.

This package was inspired by [fhir_questionnaire](https://pub.dev/packages/fhir_questionnaire). Built to allow isolated customization and different ways to render a questionnaire.

## 🔆 Getting started

```bash
flutter pub add fhir_renderer_questionnaire
```

Create a controller with your questionnaire, hand it to a renderer, and ask the controller for the response:

```dart
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key, required this.questionnaire});

  final Questionnaire questionnaire;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  late final controller = RendererQuestionnaireController(
    questionnaire: widget.questionnaire,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _submit() {
    // Shows the first missing or malformed answer, if there is one.
    final response = controller.generateQuestionnaireResponse();
    if (controller.lastFindings.isNotEmpty) return;

    // Send the response to your FHIR server.
    debugPrint(response.toJson().toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-in'),
        actions: [
          IconButton(onPressed: _submit, icon: const Icon(Icons.check)),
        ],
      ),
      body: QuestionnaireListViewRenderer(rendererController: controller),
    );
  }
}
```

## 🔆 Pick a layout

The three renderers take the same controller and the same builders, so you can switch between them freely.

| `QuestionnaireListViewRenderer` | `QuestionnairePageViewRenderer` | `QuestionnaireSliversViewRenderer` |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/list_view_renderer_example.gif" alt="List view renderer" width="240"/> | <img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/page_view_renderer_example.gif" alt="Page view renderer" width="240"/> | <img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/slivers_view_renderer_example.gif" alt="Slivers view renderer" width="240"/> |
| Everything on one page. Ideal for long questionnaires, as it uses `ListView.builder` under the hood. | One top-level item per page. Ideal for guiding the user step by step. | Built on `CustomScrollView`. Ideal for effects such as titles that stay in sight. |

```dart
QuestionnaireListViewRenderer(
  rendererController: controller,
  useExpansibleGroups: true, // Optional: groups that fold away.
)

QuestionnairePageViewRenderer(rendererController: controller)

QuestionnaireSliversViewRenderer(rendererController: controller)
```

The recordings come from the [example app](https://github.com/crianpiro/fhir_renderer_questionnaire/tree/main/example), which adds its own theme, step indicator, pinned titles and response summary.

> ❗ The builders of the `QuestionnaireSliversViewRenderer` expect you to return a `Widget` of type `Sliver`.

## 🔆 Forms that react

| Conditional questions | Exclusive options | Response review |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/conditional_questions_example.gif" alt="Follow-up questions appear after answering Yes" width="240"/> | <img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/default_choice_builder_example.gif" alt="Choosing None of these clears the other options" width="240"/> | <img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/response_review_example.gif" alt="Summary of the answers and the generated FHIR JSON" width="240"/> |
| Questions come and go with `enableWhen`, including AND/OR through `enableBehavior`. | "None of these" clears the rest, through a FHIR extension. | See which required answers are missing, and get the FHIR JSON. |

### Check the answers

```dart
// Everything that is missing or malformed, in document order. No side effects.
final findings = controller.validate();

// Scroll or page to a question, even if it hasn't been built yet.
if (findings.isNotEmpty) controller.revealFinding(findings.first);

// Whether the user has changed anything, for example to skip an autosave.
controller.isModified;
```

## 🔆 Make it yours

Each item type has a builder: `displayItemBuilder`, `fieldItemBuilder`, `boolItemBuilder`, `choiceItemBuilder`, `openChoiceItemBuilder`, `dateTimeItemBuilder`, `groupItemBuilder`, `referenceItemBuilder` and `attachmentItemBuilder`. The ones you leave out keep the default widget.

Each builder receives:
- `index`, to know its own position within the group or set of items.
- `isLastItem`, a boolean to allow last-item customization.
- `questionnaireItem`, the questionnaire item to display.

The builders for the questionnaire items that allow a user answer receive also:
- `selectedResponse`, the selected questionnaire response item.
- `onAnswerChanged`/`onAnswerOptionSelected`, to notify when the answer changes.

This one replaces the radio buttons of the `choice` items with segmented buttons:

<div align="center">

<img src="https://raw.githubusercontent.com/crianpiro/fhir_renderer_questionnaire/main/example/assets/choice_builder_example.gif" alt="Choice questions rendered as segmented buttons" width="260"/>

</div>

```dart
QuestionnaireListViewRenderer(
  rendererController: controller,
  choiceItemBuilder: (
    index,
    isLastItem,
    selectedResponse,
    questionnaireItem,
    onAnswerOptionSelected,
  ) {
    final options = questionnaireItem.answerOption ?? [];
    final answer = selectedResponse?.answer?.firstOrNull?.valueCoding?.code;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(questionnaireItem.displayTitle),
        SegmentedButton<QuestionnaireAnswerOption>(
          emptySelectionAllowed: true,
          segments: [
            for (final option in options)
              ButtonSegment(
                value: option,
                label: Text('${option.valueCoding?.display?.valueString}'),
              ),
          ],
          selected: {
            for (final option in options)
              if (answer != null && option.valueCoding?.code == answer) option,
          },
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) onAnswerOptionSelected(selection.first);
          },
        ),
      ],
    );
  },
)
```

See the builders at work in the [live demo](https://crianpiro.github.io/fhir_renderer_questionnaire/), with its code in [`custom_builder_examples.dart`](https://github.com/crianpiro/fhir_renderer_questionnaire/blob/main/example/lib/views/custom_builder_examples.dart).

## 🔆 Core Capabilities

- **Validation**: regex validation via FHIR extensions, plus default validation for integer, decimal, url and quantity types
- **Required questions**: marked with a `*`, and the first problem is revealed when generating the response
- **Conditional logic**: `enableWhen` with AND/OR behavior to show or hide items based on the answers
- **Smart keyboard types**: number pad for integers, decimal pad for decimals, URL keyboard for URLs, multiline for text
- **Read-only mode**: lock the entire questionnaire with `forceReadOnlyView`
- **Initial values**: start from existing answers with `initialQuestionnaireResponse`
- **Performance**: questions are built as they scroll into view where possible, and `enableWhen` results are cached
- **Memory management**: `dispose()` on the controller releases every focus node and text controller

### Supported FHIR extensions

| Extension | What it does |
| --- | --- |
| `questionnaire-itemControl` | Renders choices as `drop-down`, `radio-button` or `check-box` |
| `questionnaire-optionExclusive` | Makes an "all"/"none" option exclusive in multi-select items, flagged with `**` and a legend |
| `regex` | Validates the answer against your own pattern |
| `entryFormat` | Sets the message shown when that validation fails |

## 🔆 Supported Questionnaire Items

**16 of the 17 FHIR R4 item types** are supported:

- `group` - Container for nested items
- `display` - Instructional/display text
- `boolean` - Yes/No questions
- `decimal` - Decimal numbers
- `integer` - Whole numbers
- `date` - Date picker
- `dateTime` - Date and time picker
- `time` - Time picker
- `string` - Short text input
- `text` - Multi-line text input
- `url` - URL input
- `choice` - Single selection from options
- `open-choice` - Choice with free-text option
- `quantity` - Numeric value with units
- `attachment` - File upload (images, PDFs, documents)
- `reference` - Reference to FHIR resources (Practitioner, Patient, etc.)

Missing: `question` (deprecated generic type, rarely used)

## 🔆 📣 🔜 Roadmap

🔳 Support for localization extensions

❗❗ The roadmap above was created out of specific needs. If you have ideas for features or important functionality to support, please create an issue with your suggestion.

---

HL7®, and FHIR® are the registered trademarks of Health Level Seven International and their use of these trademarks does not constitute an endorsement by HL7.
