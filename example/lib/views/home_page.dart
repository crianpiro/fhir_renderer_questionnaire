import 'package:example/data/default_validation_mock.dart';
import 'package:example/data/questionnaires_mock.dart';
import 'package:example/data/regex_validation_mock.dart';
import 'package:example/views/custom_builder_examples.dart';
import 'package:example/views/focus_test_page.dart';
import 'package:example/views/questionnaire_example_page.dart';
import 'package:fhir_r4/fhir_r4.dart' show Questionnaire;
import 'package:flutter/material.dart';

class _Example {
  const _Example(this.title, this.description, this.icon, this.page);

  /// Example that renders [questionnaire] with any of the three renderers.
  _Example.questionnaire(
    this.title,
    this.description,
    this.icon,
    Questionnaire questionnaire, {
    bool readOnly = false,
  }) : page =
           (() => QuestionnaireExamplePage(
             questionnaire: questionnaire,
             title: title,
             forceReadOnly: readOnly,
           ));

  final String title;
  final String description;
  final IconData icon;
  final Widget Function() page;
}

typedef _Section = ({String title, String subtitle, List<_Example> examples});

final List<_Section> _sections = [
  (
    title: 'Questionnaires',
    subtitle: 'Realistic forms you can try in all three renderers',
    examples: [
      _Example.questionnaire(
        'Patient Demographics',
        'Text, date and choice questions in collapsible groups',
        Icons.person_outline,
        patientDemographicsQuestionnaire,
      ),
      _Example.questionnaire(
        'Health Assessment',
        'Boolean, integer, decimal and open-choice questions',
        Icons.monitor_heart_outlined,
        healthAssessmentQuestionnaire,
      ),
      _Example.questionnaire(
        'Clinical Screening',
        'Follow-up questions that appear through enableWhen',
        Icons.medical_services_outlined,
        clinicalScreeningQuestionnaire,
      ),
      _Example.questionnaire(
        'Appointment Booking',
        'Date and time pickers, plus itemControl drop-downs',
        Icons.calendar_month_outlined,
        appointmentBookingQuestionnaire,
      ),
      _Example.questionnaire(
        'Document Upload',
        'File attachments and references to FHIR resources',
        Icons.upload_file_outlined,
        documentUploadQuestionnaire,
      ),
      _Example.questionnaire(
        'All Item Types',
        'Every supported FHIR item type in a single form',
        Icons.view_list_outlined,
        allItemTypesShowcase,
      ),
      _Example.questionnaire(
        'Read-Only Demo',
        'Pre-filled answers that cannot be edited',
        Icons.lock_outline,
        readOnlyDemoQuestionnaire,
        readOnly: true,
      ),
    ],
  ),
  (
    title: 'Validation',
    subtitle: 'Feedback while the user types',
    examples: [
      _Example.questionnaire(
        'Default Validation',
        'Built-in checks for integer, decimal, url and quantity',
        Icons.check_circle_outline,
        defaultValidationExample,
      ),
      _Example.questionnaire(
        'Regex Validation',
        'Custom patterns and messages from FHIR extensions',
        Icons.pattern,
        regexValidationExample,
      ),
    ],
  ),
  (
    title: 'Custom builders',
    subtitle: 'Replace any item type with your own widget',
    examples: [
      _Example(
        'Choice',
        'Segmented buttons instead of radio buttons',
        Icons.view_column_outlined,
        () => const CustomChoiceBuilderPage(),
      ),
      _Example(
        'Boolean',
        'Switches instead of Yes / No options',
        Icons.toggle_on_outlined,
        () => const CustomBooleanBuilderPage(),
      ),
      _Example(
        'Field',
        'Text fields with hints and required markers',
        Icons.text_fields,
        () => const CustomFieldBuilderPage(),
      ),
      _Example(
        'Date & Time',
        'Field-style pickers with formatted values',
        Icons.schedule,
        () => const CustomDateTimeBuilderPage(),
      ),
      _Example(
        'Group',
        'Collapsible sections with a question count',
        Icons.folder_outlined,
        () => const CustomGroupBuilderPage(),
      ),
      _Example(
        'Display',
        'Information and warning banners',
        Icons.info_outline,
        () => const CustomDisplayBuilderPage(),
      ),
      _Example(
        'Reference',
        'Searchable list of FHIR resources',
        Icons.link,
        () => const CustomReferenceBuilderPage(),
      ),
    ],
  ),
  (
    title: 'Testing',
    subtitle: 'Behaviour checks used while developing the package',
    examples: [
      _Example(
        'Focus & EnableWhen',
        'Focus retention while conditional questions change',
        Icons.science_outlined,
        () => const FocusTestPage(),
      ),
    ],
  ),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _Hero(),
          _Content(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final section in _sections) _SectionView(section),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Centers the page content and limits its width on large screens.
class _Content extends StatelessWidget {
  const _Content({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onHero = theme.colorScheme.onPrimary;

    return ColoredBox(
      color: theme.colorScheme.onPrimaryContainer,
      child: SafeArea(
        bottom: false,
        child: _Content(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'FHIR Questionnaire Renderer',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onHero,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    'Turn FHIR R4 Questionnaires into Flutter forms and '
                    'collect valid QuestionnaireResponses.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: onHero.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final fact in const [
                      '16 item types',
                      '3 renderers',
                      'Custom builders',
                    ])
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: onHero.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Text(
                            fact,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: onHero,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView(this.section);

  static const double _gap = 12;

  final _Section section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final examples = section.examples;

    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(section.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            section.subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 320).floor().clamp(1, 3);
              return Column(
                spacing: _gap,
                children: [
                  for (var row = 0; row < examples.length; row += columns)
                    // Keeps cards of the same row equally tall.
                    IntrinsicHeight(
                      child: Row(
                        spacing: _gap,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = row; i < row + columns; i++)
                            Expanded(
                              child:
                                  i < examples.length
                                      ? _ExampleCard(examples[i])
                                      : const SizedBox(),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard(this.example);

  final _Example example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap:
            () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => example.page())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(example.icon, size: 22, color: colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(example.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      example.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
