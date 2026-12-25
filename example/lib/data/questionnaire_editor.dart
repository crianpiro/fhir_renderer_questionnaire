import 'dart:async';
import 'dart:convert';

import 'package:example/widgets/code_view.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_renderer_questionnaire/fhir_renderer_questionnaire.dart';
import 'package:flutter/foundation.dart';

/// Edits a questionnaire as JSON.
///
/// The [questionnaire] is always the last one that can be rendered. While the
/// text can't be, [error] tells why.
class QuestionnaireEditor extends ChangeNotifier {
  QuestionnaireEditor(this.original, {required this.onChanged})
    : _questionnaire = original {
    _json = _compact(textController.text);
    textController.addListener(_onTextChanged);
  }

  static const _encoder = JsonEncoder.withIndent('  ');
  static const _typingPause = Duration(milliseconds: 300);

  final Questionnaire original;

  /// Called when [questionnaire] is replaced.
  final VoidCallback onChanged;

  late final String _originalText = _encoder.convert(original.toJson());
  late final textController = CodeEditingController(text: _originalText);
  late String _text = _originalText;
  late String _json;
  Timer? _timer;

  Questionnaire get questionnaire => _questionnaire;
  Questionnaire _questionnaire;

  String? get error => _error;
  String? _error;

  bool get isModified => _text != _originalText;

  void reset() {
    textController.text = _originalText;
    _apply();
  }

  void _onTextChanged() {
    // Also called when only the cursor moves.
    if (textController.text == _text) return;
    _text = textController.text;
    _timer?.cancel();
    _timer = Timer(_typingPause, _apply);
    notifyListeners();
  }

  void _apply() {
    _timer?.cancel();
    try {
      final json = _compact(_text);
      final isChanged = json != _json;
      if (isChanged) {
        _questionnaire = parseQuestionnaire(_text);
        _json = json;
      }
      _error = null;
      if (isChanged) onChanged();
    } on FormatException catch (e) {
      _error = _describe(e, _text);
    }
    notifyListeners();
  }

  /// The same for texts that only differ in their white space.
  static String _compact(String text) => jsonEncode(jsonDecode(text));

  @override
  void dispose() {
    _timer?.cancel();
    textController.dispose();
    super.dispose();
  }
}

/// Reads a questionnaire that the renderers can show, or throws a
/// [FormatException] with a message for the user.
Questionnaire parseQuestionnaire(String text) {
  final json = jsonDecode(text);
  if (json is! Map<String, dynamic> ||
      json['resourceType'] != 'Questionnaire') {
    throw const _QuestionnaireException(
      'Start with an object whose "resourceType" is "Questionnaire".',
    );
  }
  _checkItems(json['item'], {});

  try {
    final questionnaire = Questionnaire.fromJson(json);
    // Creates the initial response, which reads all the items.
    RendererQuestionnaireController(questionnaire: questionnaire).dispose();
    return questionnaire;
  } on ArgumentError catch (e) {
    throw _QuestionnaireException('${e.message}');
  } catch (_) {
    // The FHIR models throw type errors when a value has the wrong type.
    throw const _QuestionnaireException(
      'A value is missing or has a type that FHIR does not expect.',
    );
  }
}

const _itemTypes = {
  'group',
  'display',
  'question',
  'boolean',
  'decimal',
  'integer',
  'date',
  'dateTime',
  'time',
  'string',
  'text',
  'url',
  'choice',
  'open-choice',
  'attachment',
  'reference',
  'quantity',
};

void _checkItems(Object? items, Set<String> linkIds) {
  if (items == null) return;
  if (items is! List) {
    throw const _QuestionnaireException('"item" must be a list.');
  }
  for (final item in items) {
    if (item is! Map) {
      throw const _QuestionnaireException('Every item must be an object.');
    }
    final linkId = item['linkId'];
    if (linkId is! String || linkId.isEmpty) {
      throw const _QuestionnaireException('Every item needs a "linkId".');
    }
    if (!linkIds.add(linkId)) {
      throw _QuestionnaireException('The linkId "$linkId" is used twice.');
    }
    final type = item['type'];
    if (type == null) {
      throw _QuestionnaireException('The item "$linkId" needs a "type".');
    }
    if (!_itemTypes.contains(type)) {
      throw _QuestionnaireException(
        '"$type" is not an item type. Try "string", "boolean" or "choice".',
      );
    }
    _checkItems(item['item'], linkIds);
  }
}

/// A problem with the content, as opposed to the syntax of the JSON.
class _QuestionnaireException extends FormatException {
  const _QuestionnaireException(super.message);
}

String _describe(FormatException e, String text) {
  if (e is _QuestionnaireException) return e.message;

  // Browsers only give the position, if at all, as part of the message.
  final position = RegExp(r'at position (\d+)').firstMatch(e.message)?.group(1);
  final offset = e.offset ?? int.tryParse(position ?? '');
  final line =
      offset == null
          ? RegExp(r'at line (\d+)').firstMatch(e.message)?.group(1)
          : '\n'
                  .allMatches(text.substring(0, offset.clamp(0, text.length)))
                  .length +
              1;
  const hint = 'Look for a missing comma, quote or bracket';
  return line == null ? '$hint.' : '$hint near line $line.';
}
