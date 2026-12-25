import 'package:example/data/example_catalog.dart';
import 'package:example/theme/app_theme.dart';
import 'package:example/widgets/card_illustrations.dart';
import 'package:example/widgets/code_view.dart';
import 'package:example/widgets/live_preview.dart';
import 'package:example/widgets/steady_scroll_controller.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = SteadyScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Not a lazy list, so that the live preview keeps its answers.
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Hero(),
            _Content(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final section in exampleSections) _SectionView(section),
                  const SizedBox(height: 64),
                ],
              ),
            ),
          ],
        ),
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
        constraints: const BoxConstraints(maxWidth: 1160),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Accent.teal.background, Accent.amber.background],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: _Content(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 860) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 32,
                    children: [_Pitch(), LivePreview()],
                  ),
                );
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 56),
                child: Row(
                  spacing: 64,
                  children: [
                    Expanded(child: _Pitch()),
                    SizedBox(width: 440, child: LivePreview()),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Pitch extends StatelessWidget {
  const _Pitch();

  static const _install = 'flutter pub add fhir_renderer_questionnaire';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FHIR Questionnaire Renderer',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Health forms people enjoy filling in',
          style: theme.textTheme.displaySmall?.copyWith(
            fontSize: MediaQuery.sizeOf(context).width < 600 ? 34 : null,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Give it a FHIR R4 Questionnaire and get a ready-to-use Flutter '
          'form, plus a QuestionnaireResponse with the answers. '
          'Go ahead, this one works.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 17,
            height: 1.5,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Flexible(
                child: SelectableText(
                  _install,
                  style: TextStyle(
                    fontFamily: AppTheme.monoFontFamily,
                    fontSize: 13,
                  ),
                ),
              ),
              CopyButton(text: _install),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView(this.section);

  static const double _gap = 16;

  final ExampleSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final examples = section.examples;

    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(section.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            section.subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final fitting = (constraints.maxWidth / 260).floor().clamp(1, 4);
              // Four cards fill a row of four, other counts look best in three.
              final columns =
                  fitting == 4 && examples.length % 3 != 1 ? 3 : fitting;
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
                                      ? _ExampleCard(
                                        examples[i],
                                        accent: section.accent,
                                      )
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
  const _ExampleCard(this.example, {required this.accent});

  final Example example;
  final Accent accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        hoverColor: accent.background.withValues(alpha: 0.4),
        onTap:
            () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => example.page())),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (example.illustration case final illustration?)
              CardIllustration(accent: accent, child: illustration),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (example.icon case final icon?) ...[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, size: 22, color: accent.foreground),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          example.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          example.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.45,
                            letterSpacing: 0,
                          ),
                        ),
                        if (example.footnote case final footnote?) ...[
                          const SizedBox(height: 10),
                          Text(
                            footnote,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: accent.foreground,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
