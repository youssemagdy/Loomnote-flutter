import 'package:hive/hive.dart';
import '../../../../core/constants/hive_boxes.dart';
import '../models/note_model.dart';

class NotesRepository {
  Box<NoteModel> get _box => Hive.box<NoteModel>(HiveBoxes.notesBox);

  List<NoteModel> getAllNotes() {
    final list = _box.values.toList();
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  Future<void> saveNote(NoteModel note) async => _box.put(note.id, note);
  Future<void> deleteNote(String id) async => _box.delete(id);
}