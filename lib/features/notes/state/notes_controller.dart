import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/hive_boxes.dart';
import '../data/models/note_model.dart';
import '../data/repositories/notes_repository.dart';

class NotesController extends ChangeNotifier {
  final NotesRepository _repository;

  NotesController(this._repository) {
    _loadThemeMode();
    refreshNotes();
  }

  List<NoteModel> _notes = [];
  String _searchQuery = '';
  ThemeMode _themeMode = ThemeMode.system;

  List<NoteModel> get notes {
    if (_searchQuery.trim().isEmpty) return _notes;
    final q = _searchQuery.toLowerCase();
    return _notes
        .where((n) =>
    n.title.toLowerCase().contains(q) ||
        n.description.toLowerCase().contains(q))
        .toList();
  }

  ThemeMode get themeMode => _themeMode;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void _loadThemeMode() {
    final box = Hive.box(HiveBoxes.settingsBox);
    final saved = box.get(HiveBoxes.themeModeKey, defaultValue: 'system');
    switch (saved) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final box = Hive.box(HiveBoxes.settingsBox);
    final value = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
        ? 'dark'
        : 'system';
    await box.put(HiveBoxes.themeModeKey, value);
    notifyListeners();
  }

  void refreshNotes() {
    _notes = _repository.getAllNotes();
    notifyListeners();
  }

  Future<void> upsertNote(NoteModel note) async {
    await _repository.saveNote(note);
    refreshNotes();
  }

  Future<void> togglePin(NoteModel note) async {
    await upsertNote(note.copyWith(isPinned: !note.isPinned));
  }

  Future<void> deleteNote(String id) async {
    await _repository.deleteNote(id);
    refreshNotes();
  }
}