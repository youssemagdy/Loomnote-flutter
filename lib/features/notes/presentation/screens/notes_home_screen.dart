import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/notes_controller.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key});

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _deleteWithUndo(BuildContext context, NotesController controller, note) {
    final backup = note;
    controller.deleteNote(note.id);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        content: _UndoCountdownText(
          onFinished: () {
            if (context.mounted) {
              messenger.hideCurrentSnackBar();
            }
          },
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            controller.upsertNote(backup);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotesController>();
    final notes = controller.notes;

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search notes...',
            border: InputBorder.none,
          ),
          onChanged: controller.setSearchQuery,
        )
            : const Text(
          'LoomNote',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchController.clear();
                  controller.setSearchQuery('');
                }
              });
            },
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: 'Search',
          ),
          PopupMenuButton<ThemeMode>(
            icon: const Icon(Icons.brightness_6),
            initialValue: controller.themeMode,
            onSelected: controller.setThemeMode,
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.system, child: Text('System Theme')),
              PopupMenuItem(value: ThemeMode.light, child: Text('Light Theme')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Dark Theme')),
            ],
          ),
        ],
      ),
      body: notes.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.edit_note_rounded,
              size: 64,
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your notebook is empty',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap + to craft your first note',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 96),
        itemCount: notes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final note = notes[index];
          return NoteCard(
            note: note,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NoteEditorScreen(existingNote: note),
              ),
            ),
            onTogglePin: () => controller.togglePin(note),
            onDelete: () => _deleteWithUndo(context, controller, note),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
    );
  }
}

class _UndoCountdownText extends StatefulWidget {
  final VoidCallback onFinished;

  const _UndoCountdownText({required this.onFinished});

  @override
  State<_UndoCountdownText> createState() => _UndoCountdownTextState();
}

class _UndoCountdownTextState extends State<_UndoCountdownText> {
  int _secondsLeft = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        widget.onFinished();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text('Note deleted (${_secondsLeft}s)');
  }
}