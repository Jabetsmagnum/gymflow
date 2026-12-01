import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Bouton principal avec état de chargement intégré.
class BoutonChargement extends StatelessWidget {
  const BoutonChargement({
    super.key,
    required this.libelle,
    required this.onPressed,
    this.chargement = false,
    this.icone,
    this.secondaire = false,
    this.compact = false,
  });

  final String libelle;
  final VoidCallback? onPressed;
  final bool chargement;
  final IconData? icone;
  final bool secondaire;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final contenu = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (chargement)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          )
        else if (icone != null)
          Icon(icone, size: 20),
        if (chargement || icone != null) const SizedBox(width: 10),
        Flexible(
          child: Text(
            chargement ? 'Veuillez patienter…' : libelle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (secondaire) {
      return OutlinedButton(
        onPressed: chargement ? null : onPressed,
        style: compact
            ? OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              )
            : null,
        child: contenu,
      );
    }

    return FilledButton(
      onPressed: chargement ? null : onPressed,
      style: compact
          ? FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            )
          : null,
      child: contenu,
    );
  }
}

/// Bouton icône avec zone tactile d'au moins 44 px.
class BoutonIcone extends StatelessWidget {
  const BoutonIcone({
    super.key,
    required this.icone,
    required this.onPressed,
    this.infoBulle,
    this.couleur = AppColors.texte,
    this.fond = AppColors.surfaceHaute,
  });

  final IconData icone;
  final VoidCallback? onPressed;
  final String? infoBulle;
  final Color couleur;
  final Color fond;

  @override
  Widget build(BuildContext context) {
    final bouton = Material(
      color: fond,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icone, size: 21, color: couleur),
        ),
      ),
    );

    if (infoBulle == null) return bouton;
    return Tooltip(message: infoBulle!, child: bouton);
  }
}
