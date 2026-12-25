import 'package:example/data/default_validation_mock.dart';
import 'package:example/data/questionnaires_mock.dart';
import 'package:example/data/regex_validation_mock.dart';
import 'package:example/theme/app_theme.dart';
import 'package:example/views/custom_builder_examples.dart';
import 'package:example/views/focus_test_page.dart';
import 'package:example/views/questionnaire_example_page.dart';
import 'package:example/widgets/card_illustrations.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:flutter/material.dart';

/// Entry of the showcase, presented as a card.
class Example {
  const Example({
    required this.title,
    required this.description,
    required this.page,
    this.icon,
    this.illustration,
    this.footnote,
  });

  /// Opens [questionnaire], and counts its questions in the footnote.
  Example.form({
    required this.title,
    required this.description,
    required this.icon,
    required Questionnaire questionnaire,
    bool readOnly = false,
  }) : illustration = null,
       footnote = '${_countQuestions(questionnaire.item)} questions',
       page =
           (() => QuestionnaireExamplePage(
             questionnaire: questionnaire,
             title: title,
             forceReadOnly: readOnly,
           ));

  /// Opens the demographics form with [renderer].
  Example.renderer({
    required this.title,
    required this.description,
    required this.illustration,
    required RendererType renderer,
  }) : icon = null,
       footnote = null,
       page =
           (() => QuestionnaireExamplePage(
             questionnaire: patientDemographicsQuestionnaire,
             title: 'Patient Demographics',
             initialRenderer: renderer,
           ));

  final String title;
  final String description;
  final String? footnote;
  final IconData? icon;
  final Widget? illustration;
  final Widget Function() page;

  static int _countQuestions(List<QuestionnaireItem>? items) =>
      (items ?? const []).fold(
        0,
        (count, item) =>
            count +
            switch (item.type) {
              QuestionnaireItemType.group => _countQuestions(item.item),
              QuestionnaireItemType.display_ => 0,
              _ => 1 + _countQuestions(item.item),
            },
      );
}

typedef ExampleSection =
    ({String title, String subtitle, Accent accent, List<Example> examples});

final List<ExampleSection> exampleSections = [
  (
    title: 'Pick a layout',
    subtitle: 'The same questionnaire, three ways to walk through it.',
    accent: Accent.teal,
    examples: [
      Example.renderer(
        title: 'List view',
        description: 'Everything on one page, in cards that fold away.',
        illustration: const ListIllustration(),
        renderer: RendererType.listView,
      ),
      Example.renderer(
        title: 'Page view',
        description: 'One step at a time, with a clear sense of progress.',
        illustration: const PagesIllustration(),
        renderer: RendererType.pageView,
      ),
      Example.renderer(
        title: 'Slivers view',
        description: 'Section titles stay in sight while you scroll.',
        illustration: const SliversIllustration(),
        renderer: RendererType.slivers,
      ),
    ],
  ),
  (
    title: 'Try a real form',
    subtitle: 'Fill one in, or edit its JSON and watch the form change.',
    accent: Accent.indigo,
    examples: [
      Example.form(
        title: 'Patient Demographics',
        description: 'The classic first visit: who you are and who to call.',
        icon: Icons.waving_hand_outlined,
        questionnaire: patientDemographicsQuestionnaire,
      ),
      Example.form(
        title: 'Health Assessment',
        description: 'Vitals, habits and history, with numbers and yes/no.',
        icon: Icons.favorite_outline_rounded,
        questionnaire: healthAssessmentQuestionnaire,
      ),
      Example.form(
        title: 'Clinical Screening',
        description: 'Follow-up questions appear only when they matter.',
        icon: Icons.alt_route_rounded,
        questionnaire: clinicalScreeningQuestionnaire,
      ),
      Example.form(
        title: 'Appointment Booking',
        description: 'Dates, times and drop-downs to plan a visit.',
        icon: Icons.event_available_outlined,
        questionnaire: appointmentBookingQuestionnaire,
      ),
      Example.form(
        title: 'Document Upload',
        description: 'Attach files and link to other FHIR resources.',
        icon: Icons.attach_file_rounded,
        questionnaire: documentUploadQuestionnaire,
      ),
      Example.form(
        title: 'All Item Types',
        description: 'Every supported question type in a single tour.',
        icon: Icons.widgets_outlined,
        questionnaire: allItemTypesShowcase,
      ),
    ],
  ),
  (
    title: 'Make it yours',
    subtitle: 'Swap any question type for a widget of your own.',
    accent: Accent.coral,
    examples: [
      Example(
        title: 'Choice',
        description: 'Segmented buttons instead of radio buttons.',
        illustration: const ChoiceIllustration(),
        page: () => const CustomChoiceBuilderPage(),
      ),
      Example(
        title: 'Boolean',
        description: 'Friendly switches for yes/no questions.',
        illustration: const BooleanIllustration(),
        page: () => const CustomBooleanBuilderPage(),
      ),
      Example(
        title: 'Field',
        description: 'Text fields with helpful hints.',
        illustration: const FieldIllustration(),
        page: () => const CustomFieldBuilderPage(),
      ),
      Example(
        title: 'Date & Time',
        description: 'Pickers that look like the rest of the form.',
        illustration: const DateIllustration(),
        page: () => const CustomDateTimeBuilderPage(),
      ),
      Example(
        title: 'Group',
        description: 'Collapsible sections with an item count.',
        illustration: const GroupIllustration(),
        page: () => const CustomGroupBuilderPage(),
      ),
      Example(
        title: 'Display',
        description: 'Tips and warnings that stand out.',
        illustration: const DisplayIllustration(),
        page: () => const CustomDisplayBuilderPage(),
      ),
      Example(
        title: 'Reference',
        description: 'Search for a doctor or a pharmacy by name.',
        illustration: const ReferenceIllustration(),
        page: () => const CustomReferenceBuilderPage(),
      ),
    ],
  ),
  (
    title: 'Behind the scenes',
    subtitle: 'Validation, read-only mode and conditional logic.',
    accent: Accent.amber,
    examples: [
      Example.form(
        title: 'Default Validation',
        description: 'Numbers, links and quantities are checked for you.',
        icon: Icons.verified_outlined,
        questionnaire: defaultValidationExample,
      ),
      Example.form(
        title: 'Regex Validation',
        description: 'Your own patterns and messages, from FHIR extensions.',
        icon: Icons.rule_rounded,
        questionnaire: regexValidationExample,
      ),
      Example.form(
        title: 'Read-Only Demo',
        description: 'Show a completed form without letting it change.',
        icon: Icons.lock_outline_rounded,
        questionnaire: readOnlyDemoQuestionnaire,
        readOnly: true,
      ),
      Example(
        title: 'Focus & EnableWhen',
        description: 'The cursor stays put while questions come and go.',
        icon: Icons.science_outlined,
        page: () => const FocusTestPage(),
      ),
    ],
  ),
];
