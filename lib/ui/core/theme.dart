import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const paper = Color(0xFFEDF2FF);
  static const ink = Color(0xFF0B0546);
  static const mist = Color(0xFF55537E);
  static const idle = Color(0xFF8F8F9B);
  static const hairline = Color(0xFFDDE4F7);
  static const accent = Color(0xFF1010EE);
  static const live = Color(0xFF3BAC00);
  static const band = Color(0xFFDAF5C5);
  static const cold = Color(0xFF1A8FD6);
  static const warm = Color(0xFFE08A00);
  static const hot = Color(0xFFE5322D);
}

abstract final class AppTheme {
  static final ThemeData light = _build();

  static ThemeData _build() {
    final base = ThemeData(
      fontFamily: 'Figtree',
      scaffoldBackgroundColor: AppColors.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        primary: AppColors.accent,
        surface: AppColors.paper,
        onSurface: AppColors.ink,
      ),
    );
    final t = base.textTheme;
    TextStyle? bold(TextStyle? s, double size) =>
        s?.copyWith(fontSize: size, fontWeight: FontWeight.w700);
    return base.copyWith(
      textTheme: t.copyWith(
        headlineMedium: bold(t.headlineMedium, 28),
        titleLarge: bold(t.titleLarge, 20),
        titleMedium: bold(t.titleMedium, 16),
        titleSmall: bold(t.titleSmall, 14),
        bodyMedium: t.bodyMedium?.copyWith(fontSize: 15),
        bodySmall: t.bodySmall?.copyWith(fontSize: 13, color: AppColors.mist),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: bold(t.titleMedium, 16),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          textStyle: bold(t.labelLarge, 15),
        ),
      ),
    );
  }
}
