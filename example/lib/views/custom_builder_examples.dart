import 'package:example/data/questionnaires_mock.dart';
import 'package:example/widgets/date_time_field.dart';
import 'package:example/widgets/demo_scaffold.dart';
import 'package:example/widgets/question_block.dart';
import 'package:example/widgets/segmented_choice.dart';
import 'package:example/widgets/source_panel.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Example page demonstrating custom choice builder with SegmentedChoice widget
class CustomChoiceBuilderPage extends StatelessWidget {
  const CustomChoiceBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Choice builder',
      code: builderSnippet(
        'choiceItemBuilder',
        ['selectedResponse', 'questionnaireItem', 'onAnswerOptionSelected'],
        '''
MySegmentedButtons(
      options: questionnaireItem.answerOption,
      selected: selectedResponse?.answer,
      onSelected: onAnswerOptionSelected,
    )''',
      ),
      subtitle: 'choiceItemBuilder with segmented buttons',
      questionnaire: patientDemographicsQuestionnaire,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            choiceItemBuilder: (
              index,
              isLastItem,
              selectedResponse,
              questionnaireItem,
              onAnswerOptionSelected,
            ) {
              final options = questionnaireItem.answerOption ?? [];

              return QuestionBlock(
                item: questionnaireItem,
                child: SegmentedChoice<QuestionnaireAnswerOption>(
                  values: options,
                  selectedValue: selectedOption(
                    questionnaireItem,
                    selectedResponse,
                  ),
                  valueNameResolver:
                      (value) => "${value.valueCoding?.display?.valueString}",
                  enabled: true,
                  onSelectedValueChanged: onAnswerOptionSelected,
                ),
              );
            },
          ),
    );
  }
}

/// Example page demonstrating custom boolean builder with switches
class CustomBooleanBuilderPage extends StatelessWidget {
  const CustomBooleanBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Boolean builder',
      code: builderSnippet(
        'boolItemBuilder',
        ['selectedResponse', 'questionnaireItem', 'onAnswerChanged'],
        '''
SwitchListTile(
      title: Text('\${questionnaireItem.text}'),
      value: selectedResponse?.answer?.first
              .valueBoolean?.valueBoolean ?? false,
      onChanged: onAnswerChanged,
    )''',
      ),
      subtitle: 'boolItemBuilder with switches',
      questionnaire: clinicalScreeningQuestionnaire,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            boolItemBuilder: (
              index,
              isLastItem,
              selectedResponse,
              questionnaireItem,
              onAnswerChanged,
            ) {
              final theme = Theme.of(context);
              final value =
                  selectedResponse
                      ?.answer
                      ?.firstOrNull
                      ?.valueBoolean
                      ?.valueBoolean;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Card(
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    title: Text(
                      questionnaireItem.text?.valueString ?? '',
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(switch (value) {
                      null => 'Not answered',
                      true => 'Yes',
                      false => 'No',
                    }),
                    value: value ?? false,
                    onChanged: onAnswerChanged,
                  ),
                ),
              );
            },
          ),
    );
  }
}

/// Example page demonstrating custom field builder with hints and markers
class CustomFieldBuilderPage extends StatelessWidget {
  const CustomFieldBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Field builder',
      code: builderSnippet(
        'fieldItemBuilder',
        [
          'fieldController',
          'selectedResponse',
          'questionnaireItem',
          'onAnswerChanged',
        ],
        '''
TextField(
      controller: fieldController,
      onChanged: onAnswerChanged,
      decoration: InputDecoration(
        labelText: '\${questionnaireItem.text}',
      ),
    )''',
      ),
      subtitle: 'fieldItemBuilder with hints and required markers',
      questionnaire: patientDemographicsQuestionnaire,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            fieldItemBuilder: (
              index,
              isLastItem,
              fieldController,
              selectedResponse,
              questionnaireItem,
              onAnswerChanged,
            ) {
              final label = questionnaireItem.text?.valueString?.toLowerCase();

              return QuestionBlock(
                item: questionnaireItem,
                child: TextField(
                  controller: fieldController,
                  onChanged: onAnswerChanged,
                  keyboardType: KeyboardTypeHelper.getKeyboardType(
                    questionnaireItem.type,
                  ),
                  maxLines:
                      questionnaireItem.type == QuestionnaireItemType.text
                          ? 4
                          : 1,
                  decoration: InputDecoration(
                    hintText: 'Enter ${label ?? "value"}',
                  ),
                ),
              );
            },
          ),
    );
  }
}

/// Example page demonstrating custom datetime builder with field-style pickers
class CustomDateTimeBuilderPage extends StatelessWidget {
  const CustomDateTimeBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Date & time builder',
      code: builderSnippet(
        'dateTimeItemBuilder',
        ['selectedResponse', 'questionnaireItem', 'onAnswerChanged'],
        '''
MyDateTimeField(
      item: questionnaireItem,
      selectedResponse: selectedResponse,
      onAnswerChanged: onAnswerChanged,
    )''',
      ),
      subtitle: 'dateTimeItemBuilder with field-style pickers',
      questionnaire: appointmentBookingQuestionnaire,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            dateTimeItemBuilder: (
              index,
              isLastItem,
              selectedResponse,
              questionnaireItem,
              onAnswerChanged,
            ) {
              return DateTimeField(
                item: questionnaireItem,
                selectedResponse: selectedResponse,
                onAnswerChanged: onAnswerChanged,
              );
            },
          ),
    );
  }
}

/// Example page demonstrating custom group builder with ExpansionTile
class CustomGroupBuilderPage extends StatelessWidget {
  const CustomGroupBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Group builder',
      code: builderSnippet(
        'groupItemBuilder',
        ['questionnaireItem', 'childrenAssigner'],
        '''
ExpansionTile(
      title: Text('\${questionnaireItem.text}'),
      children: [
        for (final (i, item)
            in questionnaireItem.item!.indexed)
          childrenAssigner(item, i),
      ],
    )''',
      ),
      subtitle: 'groupItemBuilder with collapsible cards',
      questionnaire: allItemTypesShowcase,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            groupItemBuilder: (
              index,
              isLastItem,
              questionnaireItem,
              childrenAssigner,
            ) {
              final theme = Theme.of(context);
              final items = questionnaireItem.item ?? [];

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Card(
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    shape: const Border(),
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    leading: Icon(
                      Icons.folder_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      questionnaireItem.text?.valueString ?? '',
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      items.length == 1 ? '1 item' : '${items.length} items',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    children: [
                      for (final (i, item) in items.indexed)
                        childrenAssigner(item, i),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

/// Example page demonstrating custom display builder
class CustomDisplayBuilderPage extends StatelessWidget {
  const CustomDisplayBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Display builder',
      code: builderSnippet(
        'displayItemBuilder',
        ['questionnaireItem'],
        '''
MyBanner(
      message: '\${questionnaireItem.text}',
    )''',
      ),
      subtitle: 'displayItemBuilder with banners',
      questionnaire: clinicalScreeningQuestionnaire,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            displayItemBuilder:
                (index, isLastItem, questionnaireItem) =>
                    DisplayBanner(item: questionnaireItem),
          ),
    );
  }
}

typedef _Resource = ({String id, String name, String detail});

/// Example page demonstrating custom reference builder with autocomplete
class CustomReferenceBuilderPage extends StatelessWidget {
  const CustomReferenceBuilderPage({super.key});

  // Mock data for FHIR resources (in a real app, this would come from a FHIR server)
  static const List<_Resource> _practitioners = [
    (id: 'pract-001', name: 'Dr. Sarah Johnson', detail: 'Family Medicine'),
    (id: 'pract-002', name: 'Dr. Michael Chen', detail: 'Internal Medicine'),
    (id: 'pract-003', name: 'Dr. Emily Williams', detail: 'Pediatrics'),
    (id: 'pract-004', name: 'Dr. James Brown', detail: 'Cardiology'),
    (id: 'pract-005', name: 'Dr. Lisa Davis', detail: 'Dermatology'),
  ];

  static const List<_Resource> _organizations = [
    (id: 'org-001', name: 'City General Hospital', detail: 'Hospital'),
    (id: 'org-002', name: 'Downtown Medical Center', detail: 'Clinic'),
    (id: 'org-003', name: 'Wellness Pharmacy', detail: 'Pharmacy'),
    (id: 'org-004', name: 'LabCorp Diagnostics', detail: 'Laboratory'),
  ];

  @override
  Widget build(BuildContext context) {
    return QuestionnaireDemo(
      title: 'Reference builder',
      code: builderSnippet(
        'referenceItemBuilder',
        [
          'referenceController',
          'displayController',
          'selectedResponse',
          'questionnaireItem',
          'onReferenceChanged',
        ],
        '''
MyResourceSearch(
      onSelected: (resource) => onReferenceChanged(
        'Practitioner/\${resource.id}',
        resource.name,
      ),
    )''',
      ),
      subtitle: 'referenceItemBuilder with resource search',
      questionnaire: documentUploadQuestionnaire,
      builder:
          (context, controller) => QuestionnaireListViewRenderer(
            rendererController: controller,
            referenceItemBuilder: (
              index,
              isLastItem,
              referenceController,
              displayController,
              selectedResponse,
              questionnaireItem,
              onReferenceChanged,
            ) {
              final text =
                  questionnaireItem.text?.valueString?.toLowerCase() ?? '';
              final isPharmacy = text.contains('pharmacy');

              return QuestionBlock(
                item: questionnaireItem,
                child: _ReferenceSearch(
                  resourceType: isPharmacy ? 'Organization' : 'Practitioner',
                  resources: isPharmacy ? _organizations : _practitioners,
                  referenceController: referenceController,
                  displayController: displayController,
                  onReferenceChanged: onReferenceChanged,
                ),
              );
            },
          ),
    );
  }
}

class _ReferenceSearch extends StatelessWidget {
  const _ReferenceSearch({
    required this.resourceType,
    required this.resources,
    required this.referenceController,
    required this.displayController,
    required this.onReferenceChanged,
  });

  final String resourceType;
  final List<_Resource> resources;
  final TextEditingController referenceController;
  final TextEditingController displayController;
  final Function(String referenceString, String displayName) onReferenceChanged;

  void _select(String reference, String display) {
    referenceController.text = reference;
    displayController.text = display;
    onReferenceChanged(reference, display);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedText = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder:
              (context, constraints) => Autocomplete<_Resource>(
                initialValue: TextEditingValue(text: displayController.text),
                displayStringForOption: (option) => option.name,
                optionsBuilder: (value) {
                  final query = value.text.toLowerCase();
                  return resources.where(
                    (resource) => resource.name.toLowerCase().contains(query),
                  );
                },
                onSelected:
                    (option) =>
                        _select('$resourceType/${option.id}', option.name),
                fieldViewBuilder:
                    (context, textController, focusNode, onSubmitted) =>
                        TextField(
                          controller: textController,
                          focusNode: focusNode,
                          onSubmitted: (_) => onSubmitted(),
                          decoration: InputDecoration(
                            hintText: 'Search ${resourceType.toLowerCase()}s',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon:
                                referenceController.text.isEmpty
                                    ? null
                                    : IconButton(
                                      icon: const Icon(Icons.close, size: 20),
                                      tooltip: 'Clear selection',
                                      onPressed: () {
                                        textController.clear();
                                        _select('', '');
                                      },
                                    ),
                          ),
                        ),
                optionsViewBuilder:
                    (context, onSelected, options) => Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 6,
                        clipBehavior: Clip.antiAlias,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: 260,
                            maxWidth: constraints.maxWidth,
                          ),
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            shrinkWrap: true,
                            children: [
                              for (final option in options)
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  title: Text(option.name),
                                  subtitle: Text(
                                    option.detail,
                                    style: mutedText,
                                  ),
                                  onTap: () => onSelected(option),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ),
        ),
        if (referenceController.text.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Linked to ${referenceController.text}', style: mutedText),
        ],
      ],
    );
  }
}
