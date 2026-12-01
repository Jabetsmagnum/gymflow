import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Badge de statut coloré (membre, abonnement, passage).
class BadgeStatut extends StatelessWidget {
  const BadgeStatut({
    super.key,
    required this.libelle,
    required this.couleur,
    this.icone,
    this.petit = false,
  });

  final String libelle;
  final Color couleur;
  final IconData? icone;
  final bool petit;

  factory BadgeStatut.membre(String statut, {bool petit = false}) {
    return switch (statut) {
      'ACTIF' => BadgeStatut(
          libelle: 'Actif',
          couleur: AppColors.succes,
          icone: Icons.check_circle_outline_rounded,
          petit: petit,
        ),
      'SUSPENDU' => BadgeStatut(
          libelle: 'Suspendu',
          couleur: AppColors.danger,
          icone: Icons.pause_circle_outline_rounded,
          petit: petit,
        ),
      _ => BadgeStatut(
          libelle: 'Expiré',
          couleur: AppColors.avertissement,
          icone: Icons.schedule_rounded,
          petit: petit,
        ),
    };
  }

  factory BadgeStatut.abonnement(String statut, {bool petit = false}) {
    return switch (statut) {
      'EN_COURS' => BadgeStatut(
          libelle: 'En cours',
          couleur: AppColors.succes,
          icone: Icons.verified_outlined,
          petit: petit,
        ),
      'ANNULE' => BadgeStatut(
          libelle: 'Annulé',
          couleur: AppColors.texteSecondaire,
          icone: Icons.block_rounded,
          petit: petit,
        ),
      _ => BadgeStatut(
          libelle: 'Expiré',
          couleur: AppColors.avertissement,
          icone: Icons.schedule_rounded,
          petit: petit,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: petit ? 8 : 10,
        vertical: petit ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: couleur.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: petit ? 11 : 13, color: couleur),
            const SizedBox(width: 4),
          ],
          Text(
            libelle,
            style: TextStyle(
              fontSize: petit ? 10.5 : 12,
              fontWeight: FontWeight.w600,
              color: couleur,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastille de notification numérique.
class PastilleNotification extends StatelessWidget {
  const PastilleNotification({super.key, required this.nombre, this.couleur});

  final int nombre;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    if (nombre <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      constraints: const BoxConstraints(minWidth: 20),
      decoration: BoxDecoration(
        color: couleur ?? AppColors.danger,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        nombre > 99 ? '99+' : '$nombre',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
