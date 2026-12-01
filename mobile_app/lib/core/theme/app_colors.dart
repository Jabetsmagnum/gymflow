import 'package:flutter/material.dart';

/// Palette de la charte GymFlow : sombre, énergique et contrastée.
class AppColors {
  const AppColors._();

  static const Color fond = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF141B23);
  static const Color surfaceHaute = Color(0xFF1B2530);
  static const Color surfaceDouce = Color(0xFF222E3A);
  static const Color bordure = Color(0xFF2A3746);

  static const Color primaire = Color(0xFFF97316);
  static const Color primaireClair = Color(0xFFFB923C);
  static const Color primaireSombre = Color(0xFFC2410C);

  static const Color succes = Color(0xFF22C55E);
  static const Color avertissement = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);

  static const Color texte = Color(0xFFF8FAFC);
  static const Color texteSecondaire = Color(0xFF94A3B8);
  static const Color texteDesactive = Color(0xFF64748B);

  static const LinearGradient degradePrincipal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF97316), Color(0xFFFB923C), Color(0xFFFBBF24)],
  );

  static const LinearGradient degradeSombre = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B2530), Color(0xFF141B23)],
  );

  static const LinearGradient degradeSucces = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF15803D), Color(0xFF22C55E)],
  );

  static const LinearGradient degradeDanger = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF991B1B), Color(0xFFEF4444)],
  );

  static const LinearGradient fondEcran = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF101820), Color(0xFF0B0F14)],
  );
}
