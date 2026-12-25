import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks that apply to the default items of both box and sliver renderers.
void main() {
  Future<RendererQuestionnaireController> pump(
    WidgetTester tester,
    List<Map<String, dynamic>> items, {
    required bool slivers,
    bool expansible = false,
  }) async {
    final controller = RendererQuestionnaireController(
      questionnaire: Questionnaire.fromJson({
        'resourceType': 'Questionnaire',
        'status': 'active',
        'item': items,
      }),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: slivers
              ? QuestionnaireSliversViewRenderer(rendererController: controller)
              : QuestionnaireListViewRenderer(
                  rendererController: controller,
                  useExpansibleGroups: expansible,
                ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  const option = {
    'answerOption': [
      {
        'valueCoding': {'code': 'a', 'display': 'A'}
      }
    ]
  };

  for (final slivers in [false, true]) {
    group(slivers ? 'slivers' : 'boxes', () {
      for (final type in [
        'string',
        'boolean',
        'date',
        'choice',
        'open-choice',
        'attachment',
        'reference',
      ]) {
        testWidgets('$type shows its title once, marked when required',
            (tester) async {
          for (final isRequired in [true, false]) {
            await tester.pumpWidget(const SizedBox());
            await pump(
              tester,
              [
                {
                  'linkId': 'q',
                  'type': type,
                  'text': 'Question',
                  'required': isRequired,
                  if (type.endsWith('choice')) ...option,
                }
              ],
              slivers: slivers,
            );
            expect(
              find.text('Question *'),
              isRequired ? findsOneWidget : findsNothing,
            );
            expect(
              find.text('Question'),
              isRequired ? findsNothing : findsOneWidget,
            );
          }
        });
      }

      testWidgets('titles of a group share position and style',
          (tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const types = [
          'string',
          'boolean',
          'date',
          'choice',
          'open-choice',
          'attachment',
          'reference',
          'display',
        ];
        await pump(
          tester,
          [
            {
              'linkId': 'g',
              'type': 'group',
              'text': 'Group',
              'item': [
                for (final type in types)
                  {
                    'linkId': type,
                    'type': type,
                    'text': 'Title of $type',
                    if (type.endsWith('choice')) ...option,
                  }
              ],
            }
          ],
          slivers: slivers,
        );

        // The header starts with an accent bar.
        final header = find.ancestor(
          of: find.text('Group'),
          matching: find.byType(Row),
        );
        final left = tester.getTopLeft(header.first).dx;
        final style =
            tester.widget<Text>(find.text('Title of ${types.first}')).style;
        for (final type in types) {
          final title = find.text('Title of $type');
          expect(tester.getTopLeft(title).dx, left, reason: type);
          expect(tester.widget<Text>(title).style, style, reason: type);
        }
      });

      testWidgets('drop-down keeps long options inside the field',
          (tester) async {
        tester.view.physicalSize = const Size(360, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final long = 'A very long answer option ' * 4;
        // An overflow fails the test.
        await pump(
          tester,
          [
            {
              'linkId': 'q',
              'type': 'choice',
              'text': 'Question',
              'extension': [
                {
                  'url':
                      'http://hl7.org/fhir/StructureDefinition/questionnaire-itemControl',
                  'valueCodeableConcept': {
                    'coding': [
                      {'code': 'drop-down'}
                    ]
                  }
                }
              ],
              'answerOption': [
                {
                  'valueCoding': {'code': 'long', 'display': long}
                }
              ],
            }
          ],
          slivers: slivers,
        );
        final field = find.byType(DropdownButtonFormField<String>);
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text(long).last);
        await tester.pumpAndSettle();

        expect(
          tester.getSize(find.text(long)).width,
          lessThan(tester.getSize(field).width),
        );
      });

      testWidgets('date picker accepts past dates', (tester) async {
        final controller = await pump(
          tester,
          [
            {'linkId': 'dob', 'type': 'date', 'text': 'Date of birth'}
          ],
          slivers: slivers,
        );
        final icon = tester.widget<Icon>(find.byIcon(Icons.calendar_month));
        final context = tester.element(find.byIcon(Icons.calendar_month));
        expect(icon.color, Theme.of(context).colorScheme.primary);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '05/20/1985');
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        final answer =
            controller.generateQuestionnaireResponse().item?.first.answer;
        expect(answer?.first.valueDate?.valueString, '1985-05-20');

        // Reopens on the selected value.
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(find.text('May 1985'), findsOneWidget);
      });
    });
  }

  for (final expansible in [false, true]) {
    testWidgets('options in a group have a Material inside the card '
        '(expansible: $expansible)', (tester) async {
      await pump(
        tester,
        [
          {
            'linkId': 'g',
            'type': 'group',
            'text': 'Group',
            'item': [
              {'linkId': 'b', 'type': 'boolean', 'text': 'Question'}
            ]
          }
        ],
        slivers: false,
        expansible: expansible,
      );

      // Without it, the color of the card hides the ink of its options.
      final material = find
          .ancestor(of: find.text('Yes'), matching: find.byType(Material))
          .first;
      final card = find.ancestor(
        of: material,
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.decoration is BoxDecoration,
        ),
      );
      expect(card, findsWidgets);
    });
  }
}
