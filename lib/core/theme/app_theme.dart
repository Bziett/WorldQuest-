import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color background = Color(0xFF05121A);
  static const Color backgroundTop = Color(0xFF0B2533);
  static const Color surface = Color(0xFF102B3A);
  static const Color surfaceSoft = Color(0xFF16384A);
  static const Color primary = Color(0xFF00B7D6);
  static const Color primaryStrong = Color(0xFF007FB2);
  static const Color limeAccent = Color(0xFFA3E635);
  static const Color textPrimary = Color(0xFFEAF4FF);
  static const Color textMuted = Color(0xFF8DA5BC);
}

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.backgroundTop,
    required this.surface,
    required this.surfaceSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.brand,
    required this.brandSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.shadow,
  });

  final Color background;
  final Color backgroundTop;
  final Color surface;
  final Color surfaceSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color brand;
  final Color brandSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color shadow;

  static const AppPalette light = AppPalette(
    background: Color(0xFFF8FAFC),
    backgroundTop: Color(0xFFFFFFFF),
    surface: Colors.white,
    surfaceSoft: Color(0xFFF1F5F9),
    textPrimary: Color(0xFF0F172B),
    textSecondary: Color(0xFF64748B),
    border: Color(0xFFE2E8F0),
    brand: Color(0xFF4F39F6),
    brandSoft: Color(0xFFEEF2FF),
    success: Color(0xFF00A66F),
    successSoft: Color(0xFFE8FFF6),
    warning: Color(0xFFBB4D00),
    warningSoft: Color(0xFFFFFBEB),
    danger: Color(0xFFEC003F),
    dangerSoft: Color(0xFFFFCCD3),
    shadow: Color(0x19000000),
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.background,
    backgroundTop: AppColors.backgroundTop,
    surface: AppColors.surface,
    surfaceSoft: AppColors.surfaceSoft,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textMuted,
    border: Color(0x3D8DA5BC),
    brand: AppColors.primary,
    brandSoft: Color(0x2413D8F4),
    success: AppColors.limeAccent,
    successSoft: Color(0x24A3E635),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x24FBBF24),
    danger: Color(0xFFFF6B7A),
    dangerSoft: Color(0x24FF6B7A),
    shadow: Color(0x66000000),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? backgroundTop,
    Color? surface,
    Color? surfaceSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? brand,
    Color? brandSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      backgroundTop: backgroundTop ?? this.backgroundTop,
      surface: surface ?? this.surface,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      brand: brand ?? this.brand,
      brandSoft: brandSoft ?? this.brandSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }

    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      backgroundTop: Color.lerp(backgroundTop, other.backgroundTop, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppThemeColors on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final BorderRadius inputBorderRadius = BorderRadius.circular(12);
    final Color lightOutline = const Color(0xFF64748B).withValues(alpha: 0.35);
    final BorderSide inputBorderSide = BorderSide(
      color: lightOutline.withValues(alpha: 0.5),
    );
    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: inputBorderRadius,
      borderSide: inputBorderSide,
    );

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primaryStrong,
      secondary: AppColors.primary,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSurface: const Color(0xFF0F172B),
      outline: lightOutline,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      extensions: const <ThemeExtension<dynamic>>[AppPalette.light],
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: TextStyle(color: lightOutline),
        hintStyle: TextStyle(color: lightOutline),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.25),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1E293B),
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData dark() {
    final BorderRadius inputBorderRadius = BorderRadius.circular(12);
    final BorderSide inputBorderSide = BorderSide(
      color: AppColors.textMuted.withValues(alpha: 0.25),
    );
    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: inputBorderRadius,
      borderSide: inputBorderSide,
    );

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.primaryStrong,
      surface: AppColors.surface,
      onPrimary: AppColors.textPrimary,
      onSurface: AppColors.textPrimary,
      outline: AppColors.textMuted.withValues(alpha: 0.35),
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      extensions: const <ThemeExtension<dynamic>>[AppPalette.dark],
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface.withValues(alpha: 0.75),
        labelStyle: const TextStyle(color: AppColors.textMuted),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.25),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceSoft,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
