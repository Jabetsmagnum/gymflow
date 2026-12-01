import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Thème Material 3 sombre de GymFlow (Outfit pour les titres, Work Sans pour le texte).
class AppTheme {
  const AppTheme._();

  static TextStyle _outfit(
    double taille,
    FontWeight poids, {
    Color couleur = AppColors.texte,
    double? hauteur,
    double espacement = -0.2,
  }) =>
      GoogleFonts.outfit(
        fontSize: taille,
        fontWeight: poids,
        color: couleur,
        height: hauteur,
        letterSpacing: espacement,
      );

  static TextStyle _workSans(
    double taille,
    FontWeight poids, {
    Color couleur = AppColors.texte,
    double? hauteur,
  }) =>
      GoogleFonts.workSans(
        fontSize: taille,
        fontWeight: poids,
        color: couleur,
        height: hauteur,
      );

  static ThemeData get sombre {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);

    final schema = ColorScheme.fromSeed(
      seedColor: AppColors.primaire,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.primaire,
      onPrimary: AppColors.fond,
      primaryContainer: AppColors.primaire.withValues(alpha: 0.18),
      onPrimaryContainer: AppColors.primaireClair,
      secondary: AppColors.primaireClair,
      onSecondary: AppColors.fond,
      surface: AppColors.surface,
      onSurface: AppColors.texte,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.bordure,
    );

    final textTheme = TextTheme(
      displayLarge: _outfit(40, FontWeight.w800),
      displayMedium: _outfit(34, FontWeight.w800),
      displaySmall: _outfit(30, FontWeight.w700),
      headlineLarge: _outfit(28, FontWeight.w700),
      headlineMedium: _outfit(24, FontWeight.w700),
      headlineSmall: _outfit(20, FontWeight.w700),
      titleLarge: _outfit(18, FontWeight.w600),
      titleMedium: _outfit(16, FontWeight.w600),
      titleSmall: _workSans(14, FontWeight.w600),
      bodyLarge: _workSans(16, FontWeight.w400, hauteur: 1.5),
      bodyMedium: _workSans(14, FontWeight.w400, hauteur: 1.45),
      bodySmall: _workSans(12, FontWeight.w400, couleur: AppColors.texteSecondaire),
      labelLarge: _workSans(14, FontWeight.w600),
      labelMedium: _workSans(12, FontWeight.w500),
      labelSmall: _workSans(11, FontWeight.w500, couleur: AppColors.texteSecondaire),
    );

    return base.copyWith(
      colorScheme: schema,
      scaffoldBackgroundColor: AppColors.fond,
      textTheme: textTheme,
      primaryColor: AppColors.primaire,
      dividerColor: AppColors.bordure,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.texte,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 20),
        iconTheme: const IconThemeData(color: AppColors.texte),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.bordure),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceHaute,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.texteDesactive),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.texteSecondaire),
        prefixIconColor: AppColors.texteSecondaire,
        suffixIconColor: AppColors.texteSecondaire,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.bordure),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.bordure),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaire, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaire,
          foregroundColor: AppColors.fond,
          disabledBackgroundColor: AppColors.primaire.withValues(alpha: 0.35),
          disabledForegroundColor: AppColors.fond.withValues(alpha: 0.55),
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaire,
          foregroundColor: AppColors.fond,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.texte,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.bordure),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaire,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceHaute,
        selectedColor: AppColors.primaire,
        disabledColor: AppColors.surfaceHaute,
        labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.texteSecondaire),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.fond,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.bordure),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        showCheckmark: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primaire.withValues(alpha: 0.16),
        height: 72,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((etats) {
          final selectionne = etats.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: selectionne ? FontWeight.w700 : FontWeight.w500,
            color: selectionne ? AppColors.primaire : AppColors.texteSecondaire,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((etats) {
          final selectionne = etats.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selectionne ? AppColors.primaire : AppColors.texteSecondaire,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHaute,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: AppColors.primaire,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.bordure,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primaire,
        unselectedLabelColor: AppColors.texteSecondaire,
        indicatorColor: AppColors.primaire,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaire,
        linearTrackColor: AppColors.surfaceHaute,
        circularTrackColor: AppColors.surfaceHaute,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.bordure, thickness: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primaire,
        selectionColor: AppColors.primaire.withValues(alpha: 0.35),
        selectionHandleColor: AppColors.primaire,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceHaute,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.bordure),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: AppColors.texte),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (etats) => etats.contains(WidgetState.selected)
              ? AppColors.primaire
              : AppColors.texteSecondaire,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (etats) => etats.contains(WidgetState.selected)
              ? AppColors.primaire.withValues(alpha: 0.3)
              : AppColors.surfaceHaute,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (etats) => etats.contains(WidgetState.selected)
              ? AppColors.primaire
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.fond),
        side: const BorderSide(color: AppColors.texteSecondaire),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.surfaceHaute,
        headerForegroundColor: AppColors.texte,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
