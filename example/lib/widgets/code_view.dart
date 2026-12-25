import 'dart:convert';

import 'package:example/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _background = Color(0xFF1D2B36);
const _plain = TextStyle(
  fontFamily: AppTheme.monoFontFamily,
  fontSize: 12.5,
  height: 1.6,
  color: Color(0xFFD7E0E6),
);
const _comment = TextStyle(color: Color(0xFF8DA0AD));
const _string = TextStyle(color: Color(0xFFF2C98A));
const _name = TextStyle(color: Color(0xFF7FD6CB));
const _literal = TextStyle(color: Color(0xFFF59E83));

/// Comments, strings (JSON keys are followed by a colon), named arguments
/// and types, and literals.
final _tokens = RegExp(
  r'''(//[^\n]*)|("(?:\\.|[^"\\\n])*"(?=\s*:))|("(?:\\.|[^"\\\n])*"|'[^'\n]*')|(\b[a-z]\w*(?=:)|\b[A-Z]\w*)|(\b(?:true|false|null|final|const|\d+(?:\.\d+)?)\b)''',
);

/// Dark panel with highlighted, selectable source code and a copy button.
class CodeView extends StatelessWidget {
  const CodeView(this.code, {super.key, String? copyText})
    : _copyText = copyText ?? code;

  factory CodeView.json(Map<String, dynamic> json) => CodeView(
    _encoder.convert(_shorten(json)),
    copyText: _encoder.convert(json),
  );

  static const _encoder = JsonEncoder.withIndent('  ');

  final String code;
  final String _copyText;

  /// Shortens long strings: laying out a Base64 attachment would freeze the UI.
  static Object? _shorten(Object? json) => switch (json) {
    final Map map => {
      for (final entry in map.entries) entry.key: _shorten(entry.value),
    },
    final List list => [for (final value in list) _shorten(value)],
    final String text when text.length > 500 =>
      '${text.substring(0, 60)}… (${text.length} characters)',
    _ => json,
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              // Not primary, as several of these can be alive at once.
              primary: false,
              // Long lines scroll sideways, wrapping would break the indentation.
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(18),
                child: SelectableText.rich(
                  TextSpan(children: _highlight(code)),
                  style: _plain,
                ),
              ),
            ),
          ),
          Positioned(bottom: 10, right: 10, child: CopyButton(text: _copyText)),
        ],
      ),
    );
  }
}

List<TextSpan> _highlight(String code) {
  final spans = <TextSpan>[];
  var end = 0;
  for (final match in _tokens.allMatches(code)) {
    spans.add(TextSpan(text: code.substring(end, match.start)));
    spans.add(
      TextSpan(
        text: match[0],
        style:
            match[1] != null
                ? _comment
                : match[2] != null || match[4] != null
                ? _name
                : match[3] != null
                ? _string
                : _literal,
      ),
    );
    end = match.end;
  }
  return spans..add(TextSpan(text: code.substring(end)));
}

/// Highlights the code while it is edited.
class CodeEditingController extends TextEditingController {
  CodeEditingController({super.text});

  String? _highlightedText;
  List<TextSpan> _spans = const [];

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    // Also called when only the cursor moves.
    if (_highlightedText != text) {
      _highlightedText = text;
      _spans = _highlight(text);
    }
    return TextSpan(style: style, children: _spans);
  }
}

/// Looks like a [CodeView] that can be edited.
class CodeEditor extends StatelessWidget {
  const CodeEditor({super.key, required this.controller});

  final CodeEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: TextField(
              controller: controller,
              expands: true,
              maxLines: null,
              style: _plain,
              cursorColor: Colors.white,
              textAlignVertical: TextAlignVertical.top,
              keyboardType: TextInputType.multiline,
              autocorrect: false,
              enableSuggestions: false,
              // Typographic quotes and dashes would break the code.
              smartQuotesType: SmartQuotesType.disabled,
              smartDashesType: SmartDashesType.disabled,
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.all(18),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            right: 10,
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => CopyButton(text: controller.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Copies [text] and confirms in place.
class CopyButton extends StatefulWidget {
  const CopyButton({super.key, required this.text});

  final String text;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
  }

  @override
  void didUpdateWidget(CopyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _copied = false;
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: _copy,
      tooltip: _copied ? 'Copied' : 'Copy',
      icon: Icon(_copied ? Icons.check : Icons.copy_rounded, size: 18),
      style: IconButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xFF33444F),
      ),
    );
  }
}
