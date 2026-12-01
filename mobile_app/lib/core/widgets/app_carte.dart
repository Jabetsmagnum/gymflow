import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Carte de contenu standard de l'application.
class AppCarte extends StatelessWidget {
  const AppCarte({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.couleur,
    this.bordure,
    this.onTap,
    this.degrade,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? couleur;
  final Color? bordure;
  final VoidCallback? onTap;
  final Gradient? degrade;

  @override
  Widget build(BuildContext context) {
    final contenu = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: degrade == null ? (couleur ?? AppColors.surface) : null,
        gradient: degrade,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bordure ?? AppColors.bordure),
      ),
      child: child,
    );

    if (onTap == null) return contenu;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: contenu,
      ),
    );
  }
}
