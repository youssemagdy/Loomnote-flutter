import 'package:flutter/material.dart';

enum NoteDirectionMode { auto, rtl, ltr, center }

class TextDirectionHelper {
  static final RegExp _arabicRegex =
  RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]');
  static final RegExp _latinRegex = RegExp(r'[A-Za-z]');

  static TextDirection resolveLineDirection(String line, NoteDirectionMode mode) {
    if (mode == NoteDirectionMode.rtl) return TextDirection.rtl;
    if (mode == NoteDirectionMode.ltr) return TextDirection.ltr;
    if (mode == NoteDirectionMode.center) return TextDirection.ltr;

    for (final rune in line.runes) {
      final char = String.fromCharCode(rune);
      if (char.trim().isEmpty) continue;
      if (_arabicRegex.hasMatch(char)) return TextDirection.rtl;
      if (_latinRegex.hasMatch(char)) return TextDirection.ltr;
    }
    return TextDirection.ltr;
  }

  static TextDirection resolveDirection(String text, NoteDirectionMode mode) {
    if (mode == NoteDirectionMode.rtl) return TextDirection.rtl;
    if (mode == NoteDirectionMode.ltr) return TextDirection.ltr;
    if (mode == NoteDirectionMode.center) return TextDirection.ltr;

    final lines = text.split('\n');
    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      return resolveLineDirection(line, NoteDirectionMode.auto);
    }
    return TextDirection.ltr;
  }

  static TextAlign resolveAlign(String text, NoteDirectionMode mode) {
    if (mode == NoteDirectionMode.center) return TextAlign.center;
    if (mode == NoteDirectionMode.rtl) return TextAlign.right;
    if (mode == NoteDirectionMode.ltr) return TextAlign.left;
    return resolveDirection(text, NoteDirectionMode.auto) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
  }

  /// يحافظ على اتجاه الكلمات الإنجليزية داخل سطر عربي (والعكس) بدون قلب الترتيب
  static String isolateBidiRuns(String text, TextDirection baseDir) {
    if (text.isEmpty) return text;
    const lri = '\u2066';
    const rli = '\u2067';
    const pdi = '\u2069';

    if (baseDir == TextDirection.rtl) {
      return text.replaceAllMapped(
        RegExp(r'[A-Za-z0-9][A-Za-z0-9\s._:/-]*[A-Za-z0-9]|[A-Za-z0-9]'),
            (m) => '$lri${m.group(0)}$pdi',
      );
    } else {
      return text.replaceAllMapped(
        RegExp(r'[\u0600-\u06FF][\u0600-\u06FF\s،؛؟]*[\u0600-\u06FF]|[\u0600-\u06FF]'),
            (m) => '$rli${m.group(0)}$pdi',
      );
    }
  }
}