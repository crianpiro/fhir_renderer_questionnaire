import 'package:example/data/questionnaires_mock.dart';
import 'package:example/main.dart';
import 'package:example/theme/app_theme.dart';
import 'package:example/views/custom_builder_examples.dart';
import 'package:example/views/questionnaire_example_page.dart';
import 'package:example/widgets/code_view.dart';
import 'package:example/widgets/live_preview.dart';
import 'package:example/widgets/segmented_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _phone = Size(360, 740);
const _desktop = Size(1440, 900);

const _titles = [
  'List view',
  'Page view',
  'Slivers view',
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

/// Loads the bundled fonts: glyphs of the test font are twice as wide.
Future<void> _loadFonts() async {
  const fonts = {
    AppTheme.fontFamily: ['Regular', 'Medium', 'SemiBold', 'Bold'],
    AppTheme.monoFontFamily: ['Regular'],
  };
  for (final MapEntry(key: family, value: weights) in fonts.entries) {
    final loader = FontLoader(family);
    for (final weight in weights) {
      final file = '${family.replaceAll(' ', '')}-$weight.ttf';
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  // A layout overflow fails these tests.
  for (final (name, size) in [('phone', _phone), ('desktop', _desktop)]) {
    for (final title in _titles) {
      testWidgets('opens and reviews "$title" on $name', (tester) async {
        _useSize(tester, size);
        await tester.pumpWidget(const MyApp());

        await tester.scrollUntilVisible(
          find.text(title).hitTestable(),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();

        if (size == _phone) await tester.tap(find.byTooltip('View code'));
        await tester.pumpAndSettle();
        expect(find.textContaining('rendererController'), findsOneWidget);
        await tester.tap(find.text('Edit FHIR Definition'));
        await tester.pumpAndSettle();
        expect(find.textContaining('"Questionnaire"'), findsOneWidget);
        if (size == _phone) await tester.tapAt(const Offset(180, 10));
        await tester.pumpAndSettle();

        for (final renderer in ['Pages', 'Slivers', 'List']) {
          if (find.text(renderer).evaluate().isEmpty) continue;
          await tester.tap(find.text(renderer));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Review response'));
        await tester.pumpAndSettle();
        expect(find.text('Your response'), findsOneWidget);

        await tester.tap(find.text('FHIR JSON'));
        await tester.pumpAndSettle();
        expect(find.textContaining('"QuestionnaireResponse"'), findsOneWidget);
      });
    }
  }

  testWidgets('live preview shows the response to its form', (tester) async {
    _useSize(tester, _desktop);
    await tester.pumpWidget(const MyApp());
    final top = tester.getTopLeft(find.byType(LivePreview)).dy;
    await tester.enterText(find.byType(TextField).first, 'Ada');
    await tester.pump();
    await tester.tap(find.text('Unwell').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.text('Tell us a bit more'), findsOneWidget);
    // Focusing a question must not move the page.
    expect(tester.getTopLeft(find.byType(LivePreview)).dy, top);

    await tester.tap(find.text('Response'));
    await tester.pumpAndSettle();
    expect(find.textContaining('"Ada"'), findsOneWidget);
    expect(find.textContaining('"unwell"'), findsOneWidget);
  });

  testWidgets('follows the edited questionnaire', (tester) async {
    _useSize(tester, _desktop);
    await _pumpDemographics(tester);
    await tester.tap(find.text('Edit FHIR Definition'));
    await tester.pumpAndSettle();
    final editor = find.byWidgetPredicate(
      (w) => w is TextField && w.controller is CodeEditingController,
    );
    final original = tester.widget<TextField>(editor).controller!.text;
    Future<void> edit(String text) async {
      await tester.enterText(editor, text);
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }

    // Keeps the scroll position, for edits of questions further down.
    final list = find.byType(ListView);
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    double offset() =>
        tester.widget<ListView>(list).controller!.position.pixels;
    final before = offset();
    expect(before, greaterThan(0));
    final edited = original
        .replaceFirst('"Gender"', '"Your gender"')
        .replaceFirst('"Patient Demographics"', '"My form"');
    await edit(edited);
    expect(find.text('Your gender *', findRichText: true), findsOneWidget);
    expect(find.text('My form'), findsOneWidget);
    expect(offset(), before);

    // The last form that works stays while the text is invalid.
    for (final (text, message) in [
      (edited.replaceFirst('",', '"'), 'missing comma'),
      ('{"resourceType": "Patient"}', '"resourceType" is'),
      (
        edited.replaceFirst('"type": "string"', '"type": "strin"'),
        '"strin" is not an item type',
      ),
      (
        edited.replaceFirst('"required": true', '"required": "maybe"'),
        'FhirBoolean',
      ),
      (edited.replaceAll(RegExp('"linkId": .*,'), ''), 'needs a "linkId"'),
      (
        edited.replaceAll(RegExp('"linkId": .*,'), '"linkId": "a",'),
        'used twice',
      ),
    ]) {
      await edit(text);
      expect(find.textContaining(message), findsOneWidget, reason: message);
      expect(find.text('Your gender *', findRichText: true), findsOneWidget);
    }

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Gender *', findRichText: true), findsOneWidget);
    expect(find.text('Reset'), findsNothing);
    expect(tester.widget<TextField>(editor).controller!.text, original);

    for (final renderer in ['Pages', 'Slivers']) {
      await tester.tap(find.text(renderer));
      await tester.pumpAndSettle();
      await edit(
        original.replaceFirst('"Patient Demographics"', '"$renderer!"'),
      );
      expect(find.text('$renderer!'), findsOneWidget);
    }
  });

  testWidgets('edits above the keyboard on phones', (tester) async {
    _useSize(tester, _phone);
    await _pumpDemographics(tester);
    await tester.tap(find.byTooltip('View code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit FHIR Definition'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.enterText(
      find.byType(TextField).last,
      '{"resourceType": "Questionnaire", "item": '
      '[{"linkId": "a", "type": "string", "text": "New question"}]}',
    );
    // Closed before the pause after typing is over.
    await tester.tapAt(const Offset(180, 5));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('New question'), findsOneWidget);
  });

  testWidgets('reports missing required answers', (tester) async {
    _useSize(tester, _desktop);
    await _pumpDemographics(tester);
    await tester.tap(find.text('Review response'));
    await tester.pumpAndSettle();
    expect(
      find.text('Almost there: 8 required answers are missing'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ada');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review response'));
    await tester.pumpAndSettle();
    expect(
      find.text('Almost there: 7 required answers are missing'),
      findsOneWidget,
    );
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

  testWidgets('stacked choices react on their whole row', (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: SegmentedChoice<String>(
                values: const ['Male', 'Female', 'Other', 'Prefer not to say'],
                enabled: true,
                selectedValue: null,
                valueNameResolver: (value) => value,
                onSelectedValueChanged: (value) => selected = value,
              ),
            ),
          ),
        ),
      ),
    );
    final row = tester.getRect(find.byType(SegmentedChoice<String>));
    final label = tester.getRect(find.text('Other'));
    await tester.tapAt(Offset(row.right - 8, label.center.dy));
    expect(selected, 'Other');
  });
}
