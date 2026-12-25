import 'package:example/widgets/date_time_field.dart';
import 'package:example/widgets/demo_scaffold.dart';
import 'package:example/widgets/editable_form.dart';
import 'package:example/widgets/question_block.dart';
import 'package:example/widgets/source_panel.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/material.dart';

/// Enum for selecting which renderer to use
enum RendererType {
  listView('List', Icons.view_list_outlined),
  pageView('Pages', Icons.view_carousel_outlined),
  slivers('Slivers', Icons.view_day_outlined);

  const RendererType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// A reusable example page that can display any questionnaire
/// using any of the three available renderers
class QuestionnaireExamplePage extends StatefulWidget {
  final Questionnaire questionnaire;
  final String title;
  final RendererType initialRenderer;
  final bool forceReadOnly;

  const QuestionnaireExamplePage({
    super.key,
    required this.questionnaire,
    required this.title,
    this.initialRenderer = RendererType.listView,
    this.forceReadOnly = false,
  });

  @override
  State<QuestionnaireExamplePage> createState() =>
      _QuestionnaireExamplePageState();
}

class _QuestionnaireExamplePageState extends State<QuestionnaireExamplePage>
    with EditableForm {
  late RendererType _selectedRenderer = widget.initialRenderer;

  int _page = 0;
  int _pageCount = 1;

  @override
  Questionnaire get initialQuestionnaire => widget.questionnaire;

  @override
  bool get forceReadOnly => widget.forceReadOnly;

  void _switchRenderer(RendererType type) {
    if (_selectedRenderer == type) return;

    // Each renderer gets its own controller, seeded with the current answers.
    final response = controller.generateQuestionnaireResponse();
    _selectedRenderer = type;
    _page = 0;
    _pageCount = 1;
    restartForm(response);
  }

  /// Follows the PageView: the number of pages changes with enableWhen.
  bool _onPageMetrics(ScrollMetrics metrics) {
    if (metrics is! PageMetrics || !metrics.hasContentDimensions) return false;
    final page = metrics.page?.round() ?? 0;
    final count =
        (metrics.maxScrollExtent / metrics.viewportDimension).round() + 1;
    if (page != _page || count != _pageCount) {
      setState(() {
        _page = page;
        _pageCount = count;
      });
    }
    return false;
  }

  void _goToPage(int page) {
    FocusScope.of(context).unfocus();
    controller.pageViewController?.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPaged = _selectedRenderer == RendererType.pageView;

    return DemoScaffold(
      title:
          editor.isModified
              ? editor.questionnaire.title?.valueString ?? widget.title
              : widget.title,
      subtitle: editor.questionnaire.description?.valueString,
      source: SourcePanel(code: _snippet, editor: editor),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<RendererType>(
            showSelectedIcon: false,
            segments: [
              for (final type in RendererType.values)
                ButtonSegment(
                  value: type,
                  label: Text(type.label),
                  icon: Icon(type.icon, size: 18),
                ),
            ],
            selected: {_selectedRenderer},
            onSelectionChanged: (selected) => _switchRenderer(selected.first),
          ),
          if (isPaged) ...[
            const SizedBox(height: 12),
            Text(
              'Step ${_page + 1} of $_pageCount',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: (_page + 1) / _pageCount,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
        ],
      ),
      body: KeyedSubtree(key: ObjectKey(controller), child: _buildRenderer()),
      actions: isPaged ? _buildPageActions() : _buildReviewAction(),
    );
  }

  String get _snippet => switch (_selectedRenderer) {
    RendererType.listView => rendererSnippet('QuestionnaireListViewRenderer', {
      'useExpansibleGroups': 'true',
      ..._optionalBuilders,
    }),
    RendererType.pageView => rendererSnippet(
      'QuestionnairePageViewRenderer',
      _optionalBuilders,
    ),
    RendererType.slivers => rendererSnippet(
      'QuestionnaireSliversViewRenderer',
      {'groupItemBuilder': _stickyHeaderSnippet, ..._optionalBuilders},
    ),
  };

  static const _stickyHeaderSnippet = '(...) => MyStickySection(...)';

  static const _optionalBuilders = {
    '// Optional, there are defaults\n  displayItemBuilder':
        '(...) => MyBanner(...)',
    'dateTimeItemBuilder': '(...) => MyDateTimeField(...)',
  };

  Widget _buildReviewAction() => SizedBox(
    width: double.infinity,
    child: ReviewResponseButton(controller: controller),
  );

  Widget _buildPageActions() {
    final isLastPage = _page >= _pageCount - 1;
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _page > 0 ? () => _goToPage(_page - 1) : null,
            child: const Text('Back'),
          ),
        ),
        Expanded(
          child:
              isLastPage
                  ? ReviewResponseButton(controller: controller)
                  : FilledButton(
                    onPressed: () => _goToPage(_page + 1),
                    child: const Text('Next'),
                  ),
        ),
      ],
    );
  }

  Widget _buildRenderer() {
    switch (_selectedRenderer) {
      case RendererType.listView:
        return QuestionnaireListViewRenderer(
          useExpansibleGroups: true,
          rendererController: controller,
          displayItemBuilder: _buildDisplay,
          dateTimeItemBuilder: _buildDateTime,
        );
      case RendererType.pageView:
        return NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _onPageMetrics(n.metrics),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (n) => _onPageMetrics(n.metrics),
            child: QuestionnairePageViewRenderer(
              rendererController: controller,
              displayItemBuilder: _buildDisplay,
              dateTimeItemBuilder: _buildDateTime,
            ),
          ),
        );
      case RendererType.slivers:
        return QuestionnaireSliversViewRenderer(
          rendererController: controller,
          groupItemBuilder: _buildSliverGroup,
          dateTimeItemBuilder:
              (index, isLastItem, response, item, onChanged) =>
                  SliverToBoxAdapter(
                    child: _buildDateTime(
                      index,
                      isLastItem,
                      response,
                      item,
                      onChanged,
                    ),
                  ),
          displayItemBuilder:
              (index, isLastItem, item) => SliverToBoxAdapter(
                child: _buildDisplay(index, isLastItem, item),
              ),
        );
    }
  }

  Widget _buildDisplay(int index, bool isLastItem, QuestionnaireItem item) =>
      DisplayBanner(item: item);

  Widget _buildDateTime(
    int index,
    bool isLastItem,
    QuestionnaireResponseItem? selectedResponse,
    QuestionnaireItem item,
    Function(QuestionnaireResponseAnswer answer) onAnswerChanged,
  ) => DateTimeField(
    item: item,
    selectedResponse: selectedResponse,
    onAnswerChanged: onAnswerChanged,
  );

  Widget _buildSliverGroup(
    int index,
    bool isLastItem,
    QuestionnaireItem questionnaireItem,
    Widget Function(QuestionnaireItem questionnaireItem, int index)
    childrenAssigner,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SliverMainAxisGroup(
      slivers: [
        SliverAppBar(
          key: Key("${questionnaireItem.linkId.valueString}"),
          pinned: true,
          primary: false,
          automaticallyImplyLeading: false,
          toolbarHeight: 52,
          titleSpacing: 16,
          backgroundColor: colorScheme.primaryContainer,
          shape: const Border(),
          title: Text(
            questionnaireItem.text?.valueString ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        if (questionnaireItem.item != null)
          DecoratedSliver(
            decoration: BoxDecoration(color: colorScheme.surface),
            sliver: SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              sliver: SliverMainAxisGroup(
                slivers: List.generate(
                  questionnaireItem.item!.length,
                  (i) => childrenAssigner(questionnaireItem.item![i], i),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
