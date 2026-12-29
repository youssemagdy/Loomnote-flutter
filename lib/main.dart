import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'core/constants/hive_boxes.dart';
import 'core/theme/app_themes.dart';
import 'features/notes/data/models/note_model.dart';
import 'features/notes/data/repositories/notes_repository.dart';
import 'features/notes/state/notes_controller.dart';
import 'features/splash/presentation/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(NoteModelAdapter());
  await Hive.openBox<NoteModel>(HiveBoxes.notesBox);
  await Hive.openBox(HiveBoxes.settingsBox);

  runApp(const LoomNoteApp());
}

class LoomNoteApp extends StatelessWidget {
  const LoomNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotesController(NotesRepository()),
      child: Consumer<NotesController>(
        builder: (context, controller, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'LoomNote',
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: controller.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}