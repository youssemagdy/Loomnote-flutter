import 'dart:convert';
import 'package:flutter/material.dart';
import 'text_direction_helper.dart';

class TextFormatRule {
  final int start;
  final int end;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final int? highlightColorValue;

  const TextFormatRule({
    required this.start,
    required this.end,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.highlightColorValue,
  });

  bool get isEmptyStyle =>
      !bold && !italic && !underline && !strikethrough && highlightColorValue == null;

  TextFormatRule copyWith({
    int? start,
    int? end,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    int? highlightColorValue,
    bool clearHighlight = false,
  }) {
    return TextFormatRule(
      start: start ?? this.start,
      end: end ?? this.end,
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      strikethrough: strikethrough ?? this.strikethrough,
      highlightColorValue:
      clearHighlight ? null : (highlightColorValue ?? this.highlightColorValue),
    );
  }

  Map<String, dynamic> toJson() => {
    'start': start,
    'end': end,
    'bold': bold,
    'italic': italic,
    'underline': underline,
    'strikethrough': strikethrough,
    'highlight': highlightColorValue,
  };

  factory TextFormatRule.fromJson(Map<String, dynamic> json) => TextFormatRule(
    start: json['start'] as int? ?? 0,
    end: json['end'] as int? ?? 0,
    bold: json['bold'] as bool? ?? false,
    italic: json['italic'] as bool? ?? false,
    underline: json['underline'] as bool? ?? false,
    strikethrough: json['strikethrough'] as bool? ?? false,
    highlightColorValue: json['highlight'] as int?,
  );
}

class FormattedTextController extends TextEditingController {
  List<TextFormatRule> rules;
  int _lastTextLength = 0;
  bool _isAutoEditing = false;

  bool pendingBold = false;
  bool pendingItalic = false;
  bool pendingUnderline = false;
  bool pendingStrike = false;
  int? pendingHighlightColor;

  static final RegExp _numberedLinePrefix = RegExp(r'^(\d+)\.\s+');

  FormattedTextController({
    String text = '',
    List<TextFormatRule>? rules,
  })  : rules = List<TextFormatRule>.from(rules ?? const []),
        super(text: text) {
    _lastTextLength = text.length;
    addListener(_handleTextChanges);
  }

  String encodeRules() => jsonEncode(rules.map((r) => r.toJson()).toList());

  static List<TextFormatRule> decodeRules(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => TextFormatRule.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  bool get isCurrentLineNumbered {
    final currentText = text;
    if (currentText.isEmpty) return false;
    final cursor = selection.isValid ? selection.baseOffset : currentText.length;
    final lineStart = _lineStartAt(currentText, cursor);
    final lineEnd = _lineEndAt(currentText, cursor);
    final line = currentText.substring(lineStart, lineEnd);
    return _numberedLinePrefix.hasMatch(line);
  }

  int _lineStartAt(String source, int offset) {
    final clamped = offset.clamp(0, source.length);
    final idx = source.lastIndexOf('\n', (clamped - 1).clamp(0, source.length));
    return idx == -1 ? 0 : idx + 1;
  }

  int _lineEndAt(String source, int offset) {
    final clamped = offset.clamp(0, source.length);
    final idx = source.indexOf('\n', clamped);
    return idx == -1 ? source.length : idx;
  }

  void _handleTextChanges() {
    if (_isAutoEditing) {
      _lastTextLength = text.length;
      return;
    }

    final currentText = text;
    final currentLen = currentText.length;
    final diff = currentLen - _lastTextLength;

    if (diff > 0 && selection.isValid && selection.isCollapsed) {
      final cursor = selection.baseOffset.clamp(0, currentLen);
      final insertedStart = (cursor - diff).clamp(0, cursor);
      final inserted = currentText.substring(insertedStart, cursor);

      // ترقيم تلقائي عند الضغط على Enter داخل قائمة مرقمة
      if (inserted.contains('\n')) {
        final prevLineStart = _lineStartAt(currentText, insertedStart);
        final prevLine = currentText.substring(prevLineStart, insertedStart);
        final match = _numberedLinePrefix.firstMatch(prevLine);

        if (match != null) {
          final prefix = match.group(0)!;
          final bodyAfterPrefix = prevLine.substring(prefix.length).trim();

          _isAutoEditing = true;
          if (bodyAfterPrefix.isEmpty) {
            // لو السطر السابق فاضي وفيه ترقيم بس -> إزالة الترقيم بدلاً من التكرار
            final nextText = currentText.replaceRange(prevLineStart, cursor, '');
            value = TextEditingValue(
              text: nextText,
              selection: TextSelection.collapsed(offset: prevLineStart),
            );
            _removeRulesInRange(prevLineStart, cursor);
          } else {
            final currentNum = int.tryParse(match.group(1)!) ?? 1;
            final nextPrefix = '${currentNum + 1}. ';
            final nextText = currentText.replaceRange(cursor, cursor, nextPrefix);
            value = TextEditingValue(
              text: nextText,
              selection: TextSelection.collapsed(offset: cursor + nextPrefix.length),
            );
            _shiftRulesAfter(cursor, nextPrefix.length);
          }
          _isAutoEditing = false;
          _lastTextLength = text.length;
          return;
        }
      }

      if (pendingBold ||
          pendingItalic ||
          pendingUnderline ||
          pendingStrike ||
          pendingHighlightColor != null) {
        _applyRuleToRange(
          start: insertedStart,
          end: cursor,
          toggleBold: pendingBold ? true : null,
          toggleItalic: pendingItalic ? true : null,
          toggleUnderline: pendingUnderline ? true : null,
          toggleStrike: pendingStrike ? true : null,
          highlightColor: pendingHighlightColor,
          forceSet: true,
        );
      }
    } else if (diff < 0) {
      _clampRulesToLength(currentLen);
    }

    _lastTextLength = currentLen;
  }

  void _clampRulesToLength(int maxLen) {
    final updated = <TextFormatRule>[];
    for (final r in rules) {
      if (r.start >= maxLen) continue;
      final end = r.end.clamp(r.start, maxLen);
      if (end > r.start) updated.add(r.copyWith(end: end));
    }
    rules = updated;
  }

  void toggleStyle({
    String? styleKey,
    int? highlightColorValue,
    bool clearAll = false,
  }) {
    if (clearAll) {
      pendingBold = false;
      pendingItalic = false;
      pendingUnderline = false;
      pendingStrike = false;
      pendingHighlightColor = null;
      if (selection.isValid && !selection.isCollapsed) {
        _removeRulesInRange(selection.start, selection.end);
      } else {
        rules.clear();
      }
      notifyListeners();
      return;
    }

    final hasSelection =
        selection.isValid && !selection.isCollapsed && selection.end > selection.start;

    if (!hasSelection) {
      switch (styleKey) {
        case 'bold':
          pendingBold = !pendingBold;
          break;
        case 'italic':
          pendingItalic = !pendingItalic;
          break;
        case 'underline':
          pendingUnderline = !pendingUnderline;
          break;
        case 'strike':
          pendingStrike = !pendingStrike;
          break;
        case 'highlight':
          pendingHighlightColor =
          pendingHighlightColor == highlightColorValue ? null : highlightColorValue;
          break;
      }
      notifyListeners();
      return;
    }

    final start = selection.start;
    final end = selection.end;

    switch (styleKey) {
      case 'bold':
        _applyRuleToRange(
          start: start,
          end: end,
          boldValue: !_isRangeFullyStyled(start, end, (r) => r.bold),
        );
        break;
      case 'italic':
        _applyRuleToRange(
          start: start,
          end: end,
          italicValue: !_isRangeFullyStyled(start, end, (r) => r.italic),
        );
        break;
      case 'underline':
        _applyRuleToRange(
          start: start,
          end: end,
          underlineValue: !_isRangeFullyStyled(start, end, (r) => r.underline),
        );
        break;
      case 'strike':
        _applyRuleToRange(
          start: start,
          end: end,
          strikeValue: !_isRangeFullyStyled(start, end, (r) => r.strikethrough),
        );
        break;
      case 'highlight':
        final same = _isRangeFullyStyled(
          start,
          end,
              (r) => r.highlightColorValue == highlightColorValue,
        );
        _applyRuleToRange(
          start: start,
          end: end,
          highlightColor: same ? null : highlightColorValue,
          clearHighlight: same,
        );
        break;
    }
    notifyListeners();
  }

  void insertPrefixOnCurrentLine(String prefix) {
    final currentText = text;
    final cursor = selection.isValid ? selection.baseOffset : currentText.length;
    final insertPos = _lineStartAt(currentText, cursor);

    _isAutoEditing = true;
    final nextText = currentText.replaceRange(insertPos, insertPos, prefix);
    value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: cursor + prefix.length),
    );
    _shiftRulesAfter(insertPos, prefix.length);
    _lastTextLength = nextText.length;
    _isAutoEditing = false;
    notifyListeners();
  }

  /// يفعّل الترقيم التلقائي للسطر الحالي، ولو كان مفعّلاً يزيله (مثل Word)
  void toggleNumberedList() {
    final currentText = text;
    final cursor = selection.isValid ? selection.baseOffset : currentText.length;
    final lineStart = _lineStartAt(currentText, cursor);
    final lineEnd = _lineEndAt(currentText, cursor);
    final currentLine = currentText.substring(lineStart, lineEnd);

    final match = _numberedLinePrefix.firstMatch(currentLine);
    _isAutoEditing = true;

    if (match != null) {
      final prefixLen = match.group(0)!.length;
      final nextText = currentText.replaceRange(lineStart, lineStart + prefixLen, '');
      final nextCursor = (cursor - prefixLen).clamp(lineStart, nextText.length);
      value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextCursor),
      );
      _removeRulesInRange(lineStart, lineStart + prefixLen);
    } else {
      int nextNum = 1;
      if (lineStart > 0) {
        final prevLineStart = _lineStartAt(currentText, lineStart - 1);
        final prevLine = currentText.substring(prevLineStart, lineStart - 1);
        final prevMatch = _numberedLinePrefix.firstMatch(prevLine);
        if (prevMatch != null) {
          nextNum = (int.tryParse(prevMatch.group(1)!) ?? 0) + 1;
        }
      }
      final prefix = '$nextNum. ';
      final nextText = currentText.replaceRange(lineStart, lineStart, prefix);
      value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: cursor + prefix.length),
      );
      _shiftRulesAfter(lineStart, prefix.length);
    }

    _isAutoEditing = false;
    _lastTextLength = text.length;
    notifyListeners();
  }

  void _shiftRulesAfter(int pos, int delta) {
    rules = rules.map((r) {
      if (r.start >= pos) return r.copyWith(start: r.start + delta, end: r.end + delta);
      if (r.end > pos) return r.copyWith(end: r.end + delta);
      return r;
    }).toList();
  }

  bool _isRangeFullyStyled(int start, int end, bool Function(TextFormatRule) pred) {
    if (end <= start) return false;
    for (int i = start; i < end; i++) {
      final matching = rules.where((r) => r.start <= i && r.end > i);
      if (matching.isEmpty || !matching.any(pred)) return false;
    }
    return true;
  }

  void _removeRulesInRange(int start, int end) {
    final updated = <TextFormatRule>[];
    for (final r in rules) {
      if (r.end <= start || r.start >= end) {
        updated.add(r);
      } else {
        if (r.start < start) updated.add(r.copyWith(end: start));
        if (r.end > end) updated.add(r.copyWith(start: end));
      }
    }
    rules = updated;
  }

  void _applyRuleToRange({
    required int start,
    required int end,
    bool? boldValue,
    bool? italicValue,
    bool? underlineValue,
    bool? strikeValue,
    int? highlightColor,
    bool clearHighlight = false,
    bool? toggleBold,
    bool? toggleItalic,
    bool? toggleUnderline,
    bool? toggleStrike,
    bool forceSet = false,
  }) {
    final nextRules = <TextFormatRule>[];

    for (final r in rules) {
      if (r.end <= start || r.start >= end) {
        nextRules.add(r);
        continue;
      }
      if (r.start < start) nextRules.add(r.copyWith(end: start));

      final overlapStart = r.start > start ? r.start : start;
      final overlapEnd = r.end < end ? r.end : end;
      nextRules.add(
        r.copyWith(
          start: overlapStart,
          end: overlapEnd,
          bold: boldValue ?? (forceSet && toggleBold == true ? true : r.bold),
          italic: italicValue ?? (forceSet && toggleItalic == true ? true : r.italic),
          underline: underlineValue ??
              (forceSet && toggleUnderline == true ? true : r.underline),
          strikethrough:
          strikeValue ?? (forceSet && toggleStrike == true ? true : r.strikethrough),
          highlightColorValue:
          clearHighlight ? null : (highlightColor ?? r.highlightColorValue),
          clearHighlight: clearHighlight,
        ),
      );
      if (r.end > end) nextRules.add(r.copyWith(start: end));
    }

    final covered = List<bool>.filled(end - start, false);
    for (final r in nextRules) {
      final s = r.start.clamp(start, end);
      final e = r.end.clamp(start, end);
      for (int i = s; i < e; i++) {
        covered[i - start] = true;
      }
    }

    int i = 0;
    while (i < covered.length) {
      if (!covered[i]) {
        int j = i;
        while (j < covered.length && !covered[j]) {
          j++;
        }
        nextRules.add(
          TextFormatRule(
            start: start + i,
            end: start + j,
            bold: boldValue ?? (toggleBold ?? false),
            italic: italicValue ?? (toggleItalic ?? false),
            underline: underlineValue ?? (toggleUnderline ?? false),
            strikethrough: strikeValue ?? (toggleStrike ?? false),
            highlightColorValue: clearHighlight ? null : highlightColor,
          ),
        );
        i = j;
      } else {
        i++;
      }
    }

    rules = nextRules.where((r) => !r.isEmptyStyle && r.end > r.start).toList();
  }

  TextSpan buildFormattedSpan({
    required TextStyle baseStyle,
    NoteDirectionMode directionMode = NoteDirectionMode.auto,
  }) {
    final content = text;
    if (content.isEmpty) {
      return TextSpan(text: content, style: baseStyle);
    }

    final baseDir = TextDirectionHelper.resolveDirection(content, directionMode);
    final displayText = directionMode == NoteDirectionMode.center
        ? content
        : TextDirectionHelper.isolateBidiRuns(content, baseDir);

    if (rules.isEmpty || displayText != content) {
      return TextSpan(text: displayText, style: baseStyle);
    }

    final points = <int>{0, content.length};
    for (final r in rules) {
      if (r.start >= 0 && r.start <= content.length) points.add(r.start);
      if (r.end >= 0 && r.end <= content.length) points.add(r.end);
    }
    final sorted = points.toList()..sort();

    final children = <InlineSpan>[];
    for (int i = 0; i < sorted.length - 1; i++) {
      final s = sorted[i];
      final e = sorted[i + 1];
      if (e <= s) continue;

      final matching = rules.where((r) => r.start <= s && r.end >= e).toList();
      bool isBold = false;
      bool isItalic = false;
      bool isUnder = false;
      bool isStrike = false;
      Color? bgColor;

      for (final r in matching) {
        if (r.bold) isBold = true;
        if (r.italic) isItalic = true;
        if (r.underline) isUnder = true;
        if (r.strikethrough) isStrike = true;
        if (r.highlightColorValue != null) {
          bgColor = Color(r.highlightColorValue!).withValues(alpha: 0.55);
        }
      }

      final decorations = <TextDecoration>[];
      if (isUnder) decorations.add(TextDecoration.underline);
      if (isStrike) decorations.add(TextDecoration.lineThrough);

      children.add(
        TextSpan(
          text: content.substring(s, e),
          style: baseStyle.copyWith(
            fontWeight: isBold ? FontWeight.w700 : baseStyle.fontWeight,
            fontStyle: isItalic ? FontStyle.italic : baseStyle.fontStyle,
            backgroundColor: bgColor,
            color: bgColor != null ? const Color(0xFF111B21) : baseStyle.color,
            decoration: decorations.isEmpty
                ? TextDecoration.none
                : TextDecoration.combine(decorations),
          ),
        ),
      );
    }

    return TextSpan(style: baseStyle, children: children);
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    return buildFormattedSpan(baseStyle: style ?? const TextStyle());
  }
}