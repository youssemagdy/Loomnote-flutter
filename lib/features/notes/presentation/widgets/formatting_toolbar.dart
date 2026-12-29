import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatted_text_controller.dart';
import '../../../../core/utils/text_direction_helper.dart';

class FormattingToolbar extends StatefulWidget {
  final FormattedTextController controller;
  final NoteDirectionMode directionMode;
  final bool showRuledLines;
  final ValueChanged<NoteDirectionMode> onChangeDirection;
  final VoidCallback onToggleRuledLines;
  final VoidCallback onFormatChanged;

  const FormattingToolbar({
    super.key,
    required this.controller,
    required this.directionMode,
    required this.showRuledLines,
    required this.onChangeDirection,
    required this.onToggleRuledLines,
    required this.onFormatChanged,
  });

  @override
  State<FormattingToolbar> createState() => _FormattingToolbarState();
}

class _FormattingToolbarState extends State<FormattingToolbar> {
  bool _showHighlights = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              IconButton.filledTonal(
                onPressed: () {
                  c.toggleStyle(styleKey: 'bold');
                  widget.onFormatChanged();
                },
                isSelected: c.pendingBold,
                icon: const Icon(Icons.format_bold),
                tooltip: 'Bold',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.toggleStyle(styleKey: 'italic');
                  widget.onFormatChanged();
                },
                isSelected: c.pendingItalic,
                icon: const Icon(Icons.format_italic),
                tooltip: 'Italic',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.toggleStyle(styleKey: 'underline');
                  widget.onFormatChanged();
                },
                isSelected: c.pendingUnderline,
                icon: const Icon(Icons.format_underlined),
                tooltip: 'Underline',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.toggleStyle(styleKey: 'strike');
                  widget.onFormatChanged();
                },
                isSelected: c.pendingStrike,
                icon: const Icon(Icons.strikethrough_s),
                tooltip: 'Strikethrough',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () => setState(() => _showHighlights = !_showHighlights),
                isSelected: _showHighlights || c.pendingHighlightColor != null,
                icon: const Icon(Icons.format_color_fill),
                tooltip: 'Highlight',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.insertPrefixOnCurrentLine('• ');
                  widget.onFormatChanged();
                },
                icon: const Icon(Icons.format_list_bulleted),
                tooltip: 'Bullet',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.toggleNumberedList();
                  widget.onFormatChanged();
                },
                isSelected: c.isCurrentLineNumbered,
                icon: const Icon(Icons.format_list_numbered),
                tooltip: 'Numbered',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.insertPrefixOnCurrentLine('☐ ');
                  widget.onFormatChanged();
                },
                icon: const Icon(Icons.check_box_outlined),
                tooltip: 'Checklist',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: widget.onToggleRuledLines,
                isSelected: widget.showRuledLines,
                icon: const Icon(Icons.grid_4x4),
                tooltip: 'Notebook Lines',
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                onPressed: () {
                  c.toggleStyle(clearAll: true);
                  widget.onFormatChanged();
                },
                icon: const Icon(Icons.format_clear),
                tooltip: 'Clear Format',
              ),
              const SizedBox(width: 8),
              SegmentedButton<NoteDirectionMode>(
                segments: const [
                  ButtonSegment(value: NoteDirectionMode.auto, label: Text('Auto')),
                  ButtonSegment(value: NoteDirectionMode.rtl, label: Text('AR')),
                  ButtonSegment(value: NoteDirectionMode.ltr, label: Text('EN')),
                  ButtonSegment(value: NoteDirectionMode.center, label: Text('Center')),
                ],
                selected: {widget.directionMode},
                onSelectionChanged: (set) => widget.onChangeDirection(set.first),
              ),
            ],
          ),
        ),
        if (_showHighlights)
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: AppColors.highlightColors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final color = AppColors.highlightColors[index];
                final selected = c.pendingHighlightColor == color.toARGB32();
                return GestureDetector(
                  onTap: () {
                    c.toggleStyle(
                      styleKey: 'highlight',
                      highlightColorValue: color.toARGB32(),
                    );
                    widget.onFormatChanged();
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Colors.black : Colors.black26,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 16, color: Colors.black)
                        : null,
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 6),
      ],
    );
  }
}