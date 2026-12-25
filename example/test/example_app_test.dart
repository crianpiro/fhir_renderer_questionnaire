import 'package:example/data/questionnaires_mock.dart';
import 'package:example/main.dart';
import 'package:example/theme/app_theme.dart';
import 'package:example/views/custom_builder_examples.dart';
import 'package:example/views/questionnaire_example_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _phone = Size(360, 740);
const _desktop = Size(1440, 900);

const _titles = [
  'Patient Demographics',
  'Health Assessment',
  'Clinical Screening',
  'Appointment Booking',
  'Document Upload',
  'All Item Types',
  'Read-Only Demo',
  'Default Validation',
  'Regex Validation',
  'Choice',
  'Boolean',
  'Field',
  'Date & Time',
  'Group',
  'Display',
  'Reference',
  'Focus & EnableWhen',
];

void _useSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (size != _phone) return;
  // Glyphs of the test font are about twice as wide as those of real fonts.
  tester.platformDispatcher.textScaleFactorTestValue = 0.6;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _pumpDemographics(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    home: QuestionnaireExamplePage(
      questionnaire: patientDemographicsQuestionnaire,
      title: 'Demo',
    ),
  ),
);

void main() {
  // A layout overflow fails these tests.
  for (final (name, size) in [('phone', _phone), ('desktop', _desktop)]) {
    for (final title in _titles) {
      testWidgets('opens and reviews "$title" on $name', (tester) async {
        _useSize(tester, size);
        await tester.pumpWidget(const MyApp());

        await tester.scrollUntilVisible(
          find.text(title),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();

        for (final renderer in ['Pages', 'Slivers']) {
          if (find.text(renderer).evaluate().isEmpty) continue;
          await tester.tap(find.text(renderer));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Review response'));
        await tester.pumpAndSettle();
        expect(find.text('Questionnaire response'), findsOneWidget);

        await tester.tap(find.text('FHIR JSON'));
        await tester.pumpAndSettle();
        expect(find.textContaining('"QuestionnaireResponse"'), findsOneWidget);
      });
    }
  }

  testWidgets('reports missing required answers', (tester) async {
    _useSize(tester, _desktop);
    await _pumpDemographics(tester);
    await tester.tap(find.text('Review response'));
    await tester.pumpAndSettle();
    expect(find.text('8 required questions are missing'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ada');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review response'));
    await tester.pumpAndSettle();
    expect(find.text('7 required questions are missing'), findsOneWidget);
  });

  testWidgets('keeps answers when switching renderer', (tester) async {
    _useSize(tester, _desktop);
    await _pumpDemographics(tester);
    await tester.enterText(find.byType(TextField).first, 'Ada');
    // Reviewing first makes the renderer focus missing answers.
    await tester.tap(find.text('Review response'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Slivers'));
    await tester.pumpAndSettle();
    expect(find.text('Ada'), findsOneWidget);

    await tester.tap(find.text('Pages'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
  });

  testWidgets('custom choice builder replaces the selection', (tester) async {
    _useSize(tester, _desktop);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CustomChoiceBuilderPage()),
    );
    for (final option in ['Male', 'Female']) {
      await tester.ensureVisible(find.text(option));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Review response'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));
    expect(inSheet('Female'), findsOneWidget);
    expect(inSheet('Male'), findsNothing);
  });

  testWidgets('shows the picked date with its year', (tester) async {
    _useSize(tester, _desktop);
    await _pumpDemographics(tester);
    await tester.tap(find.text('Select a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('15, ${DateTime.now().year}'), findsOneWidget);
  });

  testWidgets('selects and clears a reference', (tester) async {
    _useSize(tester, _desktop);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const CustomReferenceBuilderPage(),
      ),
    );
    final search = find.widgetWithText(TextField, 'Search practitioners');
    await tester.scrollUntilVisible(
      search.hitTestable(),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(search.first, 'chen');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dr. Michael Chen'));
    await tester.pumpAndSettle();
    expect(find.text('Linked to Practitioner/pract-002'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear selection'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Linked to'), findsNothing);
  });
}
