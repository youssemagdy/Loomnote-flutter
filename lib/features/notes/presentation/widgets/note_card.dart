import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatted_text_controller.dart';
import '../../../../core/utils/text_direction_helper.dart';
import '../../data/models/note_model.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = note.colorValue != null
        ? Color(note.colorValue!)
        : theme.colorScheme.surfaceContainerHigh;
    final textColor = note.colorValue != null
        ? AppColors.readableTextColor(bgColor)
        : theme.colorScheme.onSurface;

    final firstLine = note.description
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => '');

    final sample = firstLine.isNotEmpty ? firstLine : note.title;
    final dir = TextDirectionHelper.resolveDirection(sample, note.directionMode);
    final align = TextDirectionHelper.resolveAlign(sample, note.directionMode);

    final controller = FormattedTextController(
      text: firstLine,
      rules: FormattedTextController.decodeRules(note.formatRulesJson),
    );

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withValues(alpha: 0.14)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Directionality(
            textDirection: dir,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title.isEmpty ? 'Untitled Note' : note.title,
                        textAlign: align,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20 * note.titleFontScale,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onTogglePin,
                      icon: Icon(
                        note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                        size: 20,
                        color: textColor.withValues(alpha: 0.85),
                      ),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: textColor.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
                if (firstLine.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  RichText(
                    textAlign: align,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: controller.buildFormattedSpan(
                      directionMode: note.directionMode,
                      baseStyle: TextStyle(
                        color: textColor.withValues(alpha: 0.9),
                        fontSize: 15.5 * note.bodyFontScale,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}