import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../notes/presentation/screens/notes_home_screen.dart';
import '../../notes/state/notes_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const NotesHomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool _resolveIsDark(BuildContext context, ThemeMode mode) {
    if (mode == ThemeMode.dark) return true;
    if (mode == ThemeMode.light) return false;
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<NotesController>().themeMode;
    final isDark = _resolveIsDark(context, themeMode);

    final bgColor = isDark ? const Color(0xFF0B141A) : const Color(0xFFF7F8FA);
    final accentColor = isDark ? const Color(0xFF00A884) : const Color(0xFF008069);
    final textColor = isDark ? const Color(0xFFE9EDEF) : const Color(0xFF111B21);
    final subTextColor = isDark ? const Color(0xFF8696A0) : const Color(0xFF54656F);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: isDark ? 0.16 : 0.12),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.edit_note_rounded,
                  size: 52,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'LoomNote',
                style: TextStyle(
                  color: textColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Local-first notebook',
                style: TextStyle(
                  color: subTextColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}