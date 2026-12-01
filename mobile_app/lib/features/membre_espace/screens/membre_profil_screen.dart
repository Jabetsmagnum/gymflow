import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/config/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/espace_provider.dart';

/// Profil du membre : identité, coordonnées, abonnement et déconnexion.
class MembreProfilScreen extends StatelessWidget {
  const MembreProfilScreen({super.key, required this.onDeconnexion});

  final Future<void> Function() onDeconnexion;

  @override
  Widget build(BuildContext context) {
    final espace = context.watch<EspaceProvider>().espace;
    if (espace == null) {
      return const Chargement(message: 'Chargement de votre profil…');
    }

    final membre = espace.membre;
    final auth = context.watch<AuthProvider>();
    final abonnement = espace.abonnementEnCours;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              'MON COMPTE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.primaire,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 5),
            Text('Profil', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E2A36), Color(0xFF121A22)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.primaire.withValues(alpha: 0.28),
                ),
              ),
              child: Column(
                children: [
                  AvatarMembre(
                    nomComplet: membre.nomComplet,
                    photoUrl: membre.photoUrl,
                    taille: 76,
                    bordure: AppColors.primaire,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    membre.nomComplet,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Membre depuis le ${formatDate(membre.dateInscription?.toIso8601String())}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 10),
                  BadgeStatut.membre(membre.statut.code),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _TitreSection('COORDONNÉES'),
            const SizedBox(height: 8),
            AppCarte(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  _LigneInfo(
                    icone: Icons.badge_outlined,
                    libelle: 'Matricule',
                    valeur: membre.matricule,
                  ),
                  const Divider(height: 1),
                  _LigneInfo(
                    icone: Icons.phone_outlined,
                    libelle: 'Téléphone',
                    valeur: membre.telephone,
                  ),
                  if (membre.email != null && membre.email!.isNotEmpty) ...[
                    const Divider(height: 1),
                    _LigneInfo(
                      icone: Icons.alternate_email_rounded,
                      libelle: 'Email',
                      valeur: membre.email!,
                    ),
                  ],
                  const Divider(height: 1),
                  _LigneInfo(
                    icone: Icons.account_circle_outlined,
                    libelle: 'Compte connecté',
                    valeur: auth.utilisateur?.email ?? '—',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _TitreSection('ABONNEMENT'),
            const SizedBox(height: 8),
            AppCarte(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  _LigneInfo(
                    icone: Icons.card_membership_outlined,
                    libelle: 'Formule',
                    valeur: abonnement?.planNom ?? 'Aucune',
                  ),
                  const Divider(height: 1),
                  _LigneInfo(
                    icone: Icons.event_outlined,
                    libelle: 'Fin de validité',
                    valeur: formatDate(abonnement?.dateFin?.toIso8601String()),
                  ),
                  const Divider(height: 1),
                  _LigneInfo(
                    icone: Icons.timelapse_rounded,
                    libelle: 'Jours restants',
                    valeur: abonnement == null
                        ? '—'
                        : texteJoursRestants(abonnement.joursRestants),
                    couleur: abonnement == null
                        ? AppColors.texteSecondaire
                        : couleurJoursRestants(abonnement.joursRestants),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _TitreSection('APPLICATION'),
            const SizedBox(height: 8),
            AppCarte(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  const _LigneInfo(
                    icone: Icons.info_outline_rounded,
                    libelle: 'Version',
                    valeur: 'GymFlow 1.0.0',
                  ),
                  const Divider(height: 1),
                  _LigneInfo(
                    icone: Icons.dns_outlined,
                    libelle: 'Serveur',
                    valeur: ApiConfig.baseUrl,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onDeconnexion,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: BorderSide(
                  color: AppColors.danger.withValues(alpha: 0.4),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('Se déconnecter'),
            ),
            const SizedBox(height: 14),
            Text(
              'GymFlow • ${DateTime.now().year}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.texteDesactive,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitreSection extends StatelessWidget {
  const _TitreSection(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Text(
      texte,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.texteDesactive,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _LigneInfo extends StatelessWidget {
  const _LigneInfo({
    required this.icone,
    required this.libelle,
    required this.valeur,
    this.couleur,
  });

  final IconData icone;
  final String libelle;
  final String valeur;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icone, size: 18, color: AppColors.texteSecondaire),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              libelle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              valeur,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: couleur ?? AppColors.texte,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
