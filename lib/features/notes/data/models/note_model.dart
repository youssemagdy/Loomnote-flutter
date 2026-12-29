import 'package:hive/hive.dart';
import '../../../../core/utils/text_direction_helper.dart';

class NoteModel {
  final String id;
  final String title;
  final String description;
  final String formatRulesJson;
  final int? colorValue; // null = لم يُحدَّد بعد (إجباري في النوت الجديدة)
  final NoteDirectionMode directionMode;
  final bool isPinned;
  final bool showRuledLines;
  final double titleFontScale; // 0.9 - 1.5
  final double bodyFontScale;  // 0.9 - 1.6
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.description,
    this.formatRulesJson = '[]',
    this.colorValue,
    this.directionMode = NoteDirectionMode.auto,
    this.isPinned = false,
    this.showRuledLines = true,
    this.titleFontScale = 1.0,
    this.bodyFontScale = 1.15,
    required this.updatedAt,
  });

  NoteModel copyWith({
    String? title,
    String? description,
    String? formatRulesJson,
    int? colorValue,
    bool clearColor = false,
    NoteDirectionMode? directionMode,
    bool? isPinned,
    bool? showRuledLines,
    double? titleFontScale,
    double? bodyFontScale,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      formatRulesJson: formatRulesJson ?? this.formatRulesJson,
      colorValue: clearColor ? null : (colorValue ?? this.colorValue),
      directionMode: directionMode ?? this.directionMode,
      isPinned: isPinned ?? this.isPinned,
      showRuledLines: showRuledLines ?? this.showRuledLines,
      titleFontScale: titleFontScale ?? this.titleFontScale,
      bodyFontScale: bodyFontScale ?? this.bodyFontScale,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class NoteModelAdapter extends TypeAdapter<NoteModel> {
  @override
  final int typeId = 0;

  @override
  NoteModel read(BinaryReader reader) {
    final id = reader.readString();
    final title = reader.readString();
    final description = reader.readString();
    final formatRulesJson = reader.readString();
    final hasColor = reader.readBool();
    final colorValue = hasColor ? reader.readInt() : null;
    final dirIndex =
    reader.readInt().clamp(0, NoteDirectionMode.values.length - 1);
    final isPinned = reader.readBool();
    final showRuledLines = reader.readBool();
    final millis = reader.readInt();

    double titleScale = 1.0;
    double bodyScale = 1.15;
    if (reader.availableBytes >= 16) {
      titleScale = reader.readDouble();
      bodyScale = reader.readDouble();
    }

    return NoteModel(
      id: id,
      title: title,
      description: description,
      formatRulesJson: formatRulesJson,
      colorValue: colorValue,
      directionMode: NoteDirectionMode.values[dirIndex],
      isPinned: isPinned,
      showRuledLines: showRuledLines,
      titleFontScale: titleScale,
      bodyFontScale: bodyScale,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(millis),
    );
  }

  @override
  void write(BinaryWriter writer, NoteModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..writeString(obj.description)
      ..writeString(obj.formatRulesJson)
      ..writeBool(obj.colorValue != null)
      ..writeInt(obj.colorValue ?? 0)
      ..writeInt(obj.directionMode.index)
      ..writeBool(obj.isPinned)
      ..writeBool(obj.showRuledLines)
      ..writeInt(obj.updatedAt.millisecondsSinceEpoch)
      ..writeDouble(obj.titleFontScale)
      ..writeDouble(obj.bodyFontScale);
  }
}