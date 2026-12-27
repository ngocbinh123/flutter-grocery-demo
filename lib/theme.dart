import 'package:flutter/material.dart';

abstract final class Palette {
  static const yellow = Color(0xFFFFC629);
  static const paleYellow = Color(0xFFFFF1C2);
  static const red = Color(0xFFD62B1F);
  static const paleRed = Color(0xFFFDE4E0);
  static const blue = Color(0xFF1656B8);
  static const ink = Color(0xFF1D1A16);
  static const muted = Color(0xFF6A635A);
  static const line = Color(0xFFE4DFD6);
  static const ground = Color(0xFFFFFFFF);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.red).copyWith(
    primary: Palette.red,
    onPrimary: Colors.white,
    surface: Palette.ground,
    onSurface: Palette.ink,
    error: Palette.red,
  );
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: width),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'BeVietnamPro',
    scaffoldBackgroundColor: Palette.ground,
    dividerColor: Palette.line,
    inputDecorationTheme: InputDecorationTheme(
      border: border(Palette.muted),
      enabledBorder: border(const Color(0xFF9A9287)),
      focusedBorder: border(Palette.blue, 2),
      errorMaxLines: 2,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontFamily: 'BeVietnamPro', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
