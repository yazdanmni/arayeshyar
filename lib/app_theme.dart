import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ---- Palette -------------------------------------------------------------
class C {
  static const bg = Color(0xFF05060D);
  static const bg2 = Color(0xFF0A0B16);
  static const ink = Color(0xFFF3F4FB);
  static const ink2 = Color(0xFFA6AAC2);
  static const ink3 = Color(0xFF6E7288);
  static const accent = Color(0xFF9E9EFF);
  static const accent2 = Color(0xFF7C7DF7);
  static const accentDeep = Color(0xFF4B44C9);
  static const violet = Color(0xFFB98CFF);
  static const mint = Color(0xFF4FD8A8);
  static const amber = Color(0xFFFFC46B);
  static const rose = Color(0xFFFF7C9C);
  static const blue = Color(0xFF7FB4FF);
  static const glass = Color(0xFFFFFFFF);
}

class T {
  static const _f = 'Vazirmatn';
  static const display = TextStyle(
      fontFamily: _f, fontSize: 30, fontWeight: FontWeight.w700, color: C.ink, height: 1.35);
  static const h1 = TextStyle(
      fontFamily: _f, fontSize: 23, fontWeight: FontWeight.w700, color: C.ink, height: 1.4);
  static const h2 = TextStyle(
      fontFamily: _f, fontSize: 18, fontWeight: FontWeight.w600, color: C.ink, height: 1.4);
  static const h3 = TextStyle(
      fontFamily: _f, fontSize: 15.5, fontWeight: FontWeight.w600, color: C.ink, height: 1.45);
  static const body = TextStyle(
      fontFamily: _f, fontSize: 13.5, fontWeight: FontWeight.w400, color: C.ink, height: 1.6);
  static const body2 = TextStyle(
      fontFamily: _f, fontSize: 13, fontWeight: FontWeight.w400, color: C.ink2, height: 1.6);
  static const cap = TextStyle(
      fontFamily: _f, fontSize: 11.5, fontWeight: FontWeight.w400, color: C.ink3, height: 1.5);
  static const label = TextStyle(
      fontFamily: _f, fontSize: 11, fontWeight: FontWeight.w500, color: C.ink3, height: 1.4);
  static const num = TextStyle(
      fontFamily: _f,
      fontSize: 21,
      fontWeight: FontWeight.w700,
      color: C.ink,
      height: 1.3,
      letterSpacing: 0.2);
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: C.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    colorScheme: const ColorScheme.dark(
      primary: C.accent,
      secondary: C.violet,
      surface: C.bg2,
      onSurface: C.ink,
      error: C.rose,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Vazirmatn',
      bodyColor: C.ink,
      displayColor: C.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF05060D),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    ),
    iconTheme: const IconThemeData(color: C.ink, size: 22),
    dividerColor: Colors.white12,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF1B1D2E),
      contentTextStyle: T.body,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: Colors.transparent),
  );
}
