import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/format.dart';

/// Avatar d'un membre : photo distante, photo de la galerie ou initiales.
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

  static final Map<String, Uint8List> _cachePhotos = {};

  ImageProvider? _image() {
    final valeur = photoUrl?.trim();
    if (valeur == null || valeur.isEmpty) return null;

    if (valeur.startsWith('data:image/')) {
      final separateur = valeur.indexOf(',');
      if (separateur < 0) return null;
      try {
        if (_cachePhotos.length > 80) _cachePhotos.clear();
        final octets = _cachePhotos.putIfAbsent(
          valeur,
          () => base64Decode(valeur.substring(separateur + 1)),
        );
        if (octets.isEmpty) return null;
        return MemoryImage(octets);
      } catch (_) {
        return null;
      }
    }

    return NetworkImage(valeur);
  }

  @override
  Widget build(BuildContext context) {
    final image = _image();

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
