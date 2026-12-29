import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatted_text_controller.dart';
import '../../../../core/utils/text_direction_helper.dart';
import '../../data/models/note_model.dart';
import '../../state/notes_controller.dart';
import '../widgets/color_picker.dart';
import '../widgets/formatting_toolbar.dart';
import '../widgets/ruled_notebook_canvas.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteModel? existingNote;

  const NoteEditorScreen({super.key, this.existingNote});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final FormattedTextController _descController;
  late final FocusNode _descFocusNode;

  int? _selectedColorValue;
  late NoteDirectionMode _directionMode;
  late bool _isPinned;
  late bool _showRuledLines;
  late double _titleFontScale;
  late double _bodyFontScale;

  bool _showColorPicker = false;
  bool _showFormatBar = false;
  bool _showFontControls = false;

  @override
  void initState() {
    super.initState();
    final note = widget.existingNote;
    _titleController = TextEditingController(text: note?.title ?? '');
    _descController = FormattedTextController(
      text: note?.description ?? '',
      rules: FormattedTextController.decodeRules(note?.formatRulesJson),
    );
    _selectedColorValue = note?.colorValue;
    _directionMode = note?.directionMode ?? NoteDirectionMode.auto;
    _isPinned = note?.isPinned ?? false;
    _showRuledLines = note?.showRuledLines ?? true;
    _titleFontScale = note?.titleFontScale ?? 1.0;
    _bodyFontScale = note?.bodyFontScale ?? 1.15;

    _descFocusNode = FocusNode();
    _descController.addListener(_onDescSelectionOrText);
  }

  void _onDescSelectionOrText() {
    final sel = _descController.selection;
    if (sel.isValid && !sel.isCollapsed && !_showFormatBar) {
      setState(() => _showFormatBar = true);
    }
  }

  @override
  void dispose() {
    _descController.removeListener(_onDescSelectionOrText);
    _descFocusNode.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    if (title.isEmpty && desc.isEmpty) {
      Navigator.pop(context);
      return;
    }

    if (widget.existingNote == null && _selectedColorValue == null) {
      setState(() => _showColorPicker = true);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اختار لون للنوت قبل الحفظ للتمييز'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final note = NoteModel(
      id: widget.existingNote?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: _descController.text,
      formatRulesJson: _descController.encodeRules(),
      colorValue: _selectedColorValue,
      directionMode: _directionMode,
      isPinned: _isPinned,
      showRuledLines: _showRuledLines,
      titleFontScale: _titleFontScale,
      bodyFontScale: _bodyFontScale,
      updatedAt: DateTime.now(),
    );

    await context.read<NotesController>().upsertNote(note);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCustomColor = _selectedColorValue != null;
    final bgColor = hasCustomColor
        ? Color(_selectedColorValue!)
        : theme.scaffoldBackgroundColor;
    final textColor = hasCustomColor
        ? AppColors.readableTextColor(bgColor)
        : theme.colorScheme.onSurface;
    final barBg = hasCustomColor
        ? bgColor.withValues(alpha: 0.96)
        : theme.colorScheme.surface;

    final sample = _descController.text.isNotEmpty
        ? _descController.text
        : _titleController.text;
    final resolvedDir = TextDirectionHelper.resolveDirection(sample, _directionMode);
    final resolvedAlign = TextDirectionHelper.resolveAlign(sample, _directionMode);
    final isRtl = resolvedDir == TextDirection.rtl;

    final words = _descController.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    const double topPadding = 12;
    final double titleFontSize = 24 * _titleFontScale;
    const double titleLineHeightFactor = 1.45;
    final double titleHeight = titleFontSize * titleLineHeightFactor;

    final double bodyFontSize = 16.5 * _bodyFontScale;
    const double bodyLineHeightFactor = 1.9;
    final double bodyLineHeight = bodyFontSize * bodyLineHeightFactor;
    const double gapAfterTitle = 12;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: barBg,
        foregroundColor: textColor,
        title: Text(widget.existingNote == null ? 'New Note' : 'Edit Note'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _showFontControls = !_showFontControls),
            icon: const Icon(Icons.format_size),
            tooltip: 'Font Size',
          ),
          IconButton(
            onPressed: () => setState(() => _isPinned = !_isPinned),
            icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            tooltip: 'Pin Note',
          ),
          IconButton(
            onPressed: _saveNote,
            icon: const Icon(Icons.check_rounded),
            tooltip: 'Save',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showFontControls)
            Container(
              color: barBg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Text('Title', style: TextStyle(color: textColor, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _titleFontScale,
                      min: 0.85,
                      max: 1.5,
                      onChanged: (v) => setState(() => _titleFontScale = v),
                    ),
                  ),
                  Text('Body', style: TextStyle(color: textColor, fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _bodyFontScale,
                      min: 0.9,
                      max: 1.65,
                      onChanged: (v) => setState(() => _bodyFontScale = v),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RuledNotebookCanvas(
              lineColor: textColor,
              topPadding: topPadding,
              titleHeight: titleHeight,
              gapAfterTitle: gapAfterTitle,
              bodyLineHeight: bodyLineHeight,
              showMargin: _showRuledLines,
              isRtl: isRtl,
              child: Directionality(
                textDirection: resolvedDir,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    _showRuledLines && !isRtl ? 56 : 18,
                    topPadding,
                    _showRuledLines && isRtl ? 56 : 18,
                    32,
                  ),
                  children: [
                    TextField(
                      controller: _titleController,
                      maxLines: null,
                      textAlign: resolvedAlign,
                      style: TextStyle(
                        color: textColor,
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w800,
                        height: titleLineHeightFactor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Note title...',
                        hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: gapAfterTitle),
                    TextField(
                      controller: _descController,
                      focusNode: _descFocusNode,
                      maxLines: null,
                      textAlign: resolvedAlign,
                      style: TextStyle(
                        color: textColor,
                        fontSize: bodyFontSize,
                        height: bodyLineHeightFactor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Write on your notebook...',
                        hintStyle: TextStyle(color: textColor.withValues(alpha: 0.5)),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            color: barBg,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                    child: Row(
                      children: [
                        Text(
                          '$words words',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.75),
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _showColorPicker = !_showColorPicker),
                          icon: Icon(
                            Icons.palette_outlined,
                            size: 18,
                            color: hasCustomColor ? textColor : AppColors.brandTeal,
                          ),
                          label: Text(
                            hasCustomColor ? 'Note Color' : 'Pick Color*',
                            style: TextStyle(color: textColor, fontSize: 12),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _showFormatBar = !_showFormatBar),
                          icon: Icon(Icons.text_fields, size: 18, color: textColor),
                          label: Text(
                            'Aa',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_showColorPicker)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: WhatsAppColorPicker(
                        selectedColor: bgColor,
                        onSelect: (color) => setState(() {
                          _selectedColorValue = color.toARGB32();
                          _showColorPicker = false;
                        }),
                      ),
                    ),
                  if (_showFormatBar)
                    FormattingToolbar(
                      controller: _descController,
                      directionMode: _directionMode,
                      showRuledLines: _showRuledLines,
                      onChangeDirection: (mode) =>
                          setState(() => _directionMode = mode),
                      onToggleRuledLines: () =>
                          setState(() => _showRuledLines = !_showRuledLines),
                      onFormatChanged: () => setState(() {}),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}