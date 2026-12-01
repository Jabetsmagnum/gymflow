import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/format.dart';

/// Avatar d'un membre : photo distante ou initiales colorées.
class AvatarMembre extends StatelessWidget {
  const AvatarMembre({
    super.key,
    required this.nomComplet,
    this.photoUrl,
    this.taille = 48,
    this.bordure,
  });

  final String nomComplet;
  final String? photoUrl;
  final double taille;
  final Color? bordure;

  @override
  Widget build(BuildContext context) {
    final image = photoUrl == null || photoUrl!.isEmpty
        ? null
        : NetworkImage(photoUrl!);

    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: bordure ?? AppColors.primaire.withValues(alpha: 0.4),
          width: 1.5,
        ),
        color: AppColors.surfaceHaute,
        image: image == null
            ? null
            : DecorationImage(image: image, fit: BoxFit.cover),
      ),
      alignment: Alignment.center,
      child: image != null
          ? null
          : Text(
              initiales(nomComplet),
              style: TextStyle(
                fontSize: taille * 0.32,
                fontWeight: FontWeight.w700,
                color: AppColors.primaire,
                letterSpacing: 0.5,
              ),
            ),
    );
  }
}
