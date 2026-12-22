import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Brand & Semantic Accents
  static const Color dollarLime = Color(0xFFA3E635);
  static const Color dollarDeep = Color(0xFF4D7C0F);
  static const Color bullionGold = Color(0xFFFACC15);
  static const Color richGold = Color(0xFFCA8A04);
  static const Color expenseRed = Color(0xFFEF4444);

  // Dark Theme
  static const Color darkBg = Color(0xFF111315);
  static const Color darkCard = Color(0xFF1C1F24);
  static const Color darkBorder = Color(0xFF2A2E37);
  static const Color darkText = Color(0xFFF8FAFC);
  static const Color darkSub = Color(0xFF94A3B8);

  // Light Theme
  static const Color lightBg = Color(0xFFF3F5F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightSub = Color(0xFF64748B);
}

class AppRadius {
  AppRadius._();

  static const double hero = 20;
  static const double card = 16;
  static const double control = 12;
  static const double pill = 999;
}

class IniSakuColors extends ThemeExtension<IniSakuColors> {
  final Color bg;
  final Color card;
  final Color border;
  final Color text;
  final Color sub;
  final Color income;
  final Color gold;
  final Color expense;
  final Color lime;
  final Color gridline;
  final bool isDark;

  const IniSakuColors({
    required this.bg,
    required this.card,
    required this.border,
    required this.text,
    required this.sub,
    required this.income,
    required this.gold,
    required this.expense,
    required this.lime,
    required this.gridline,
    required this.isDark,
  });

  static const dark = IniSakuColors(
    bg: AppColors.darkBg,
    card: AppColors.darkCard,
    border: AppColors.darkBorder,
    text: AppColors.darkText,
    sub: AppColors.darkSub,
    income: AppColors.dollarLime,
    gold: AppColors.bullionGold,
    expense: AppColors.expenseRed,
    lime: AppColors.dollarLime,
    gridline: AppColors.darkBorder,
    isDark: true,
  );

  static const light = IniSakuColors(
    bg: AppColors.lightBg,
    card: AppColors.lightCard,
    border: AppColors.lightBorder,
    text: AppColors.lightText,
    sub: AppColors.lightSub,
    income: AppColors.dollarDeep,
    gold: AppColors.richGold,
    expense: AppColors.expenseRed,
    lime: AppColors.dollarLime,
    gridline: AppColors.lightBorder,
    isDark: false,
  );

  @override
  IniSakuColors copyWith({
    Color? bg,
    Color? card,
    Color? border,
    Color? text,
    Color? sub,
    Color? income,
    Color? gold,
    Color? expense,
    Color? lime,
    Color? gridline,
    bool? isDark,
  }) {
    return IniSakuColors(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      border: border ?? this.border,
      text: text ?? this.text,
      sub: sub ?? this.sub,
      income: income ?? this.income,
      gold: gold ?? this.gold,
      expense: expense ?? this.expense,
      lime: lime ?? this.lime,
      gridline: gridline ?? this.gridline,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  IniSakuColors lerp(ThemeExtension<IniSakuColors>? other, double t) {
    if (other is! IniSakuColors) return this;
    return IniSakuColors(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      sub: Color.lerp(sub, other.sub, t)!,
      income: Color.lerp(income, other.income, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      lime: Color.lerp(lime, other.lime, t)!,
      gridline: Color.lerp(gridline, other.gridline, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension IniSakuThemeX on BuildContext {
  IniSakuColors get sakuColors =>
      Theme.of(this).extension<IniSakuColors>() ?? IniSakuColors.dark;
}

class AppTheme {
  AppTheme._();

  static TextStyle tabular(TextStyle base) {
    return base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData buildDark() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: AppColors.darkText,
      displayColor: AppColors.darkText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.dollarLime,
        onPrimary: AppColors.darkBg,
        secondary: AppColors.bullionGold,
        onSecondary: AppColors.darkBg,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkText,
        error: AppColors.expenseRed,
        onError: Colors.white,
        outline: AppColors.darkBorder,
      ),
      textTheme: baseText,
      dividerColor: AppColors.darkBorder,
      cardColor: AppColors.darkCard,
      extensions: const [IniSakuColors.dark],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.dollarLime, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.expenseRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.expenseRed, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.darkSub,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  static ThemeData buildLight() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.light().textTheme,
    ).apply(
      bodyColor: AppColors.lightText,
      displayColor: AppColors.lightText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.dollarLime,
        onPrimary: AppColors.darkBg,
        secondary: AppColors.richGold,
        onSecondary: Colors.white,
        surface: AppColors.lightCard,
        onSurface: AppColors.lightText,
        error: AppColors.expenseRed,
        onError: Colors.white,
        outline: AppColors.lightBorder,
      ),
      textTheme: baseText,
      dividerColor: AppColors.lightBorder,
      cardColor: AppColors.lightCard,
      extensions: const [IniSakuColors.light],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.richGold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.expenseRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.expenseRed, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.lightSub,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
