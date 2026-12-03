import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../acces/screens/historique_acces_screen.dart';
import '../../alertes/providers/alertes_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../membres/providers/membres_provider.dart';
import '../../membre_espace/providers/espace_provider.dart';
import '../../plans/screens/plans_screen.dart';
import '../../utilisateurs/providers/utilisateurs_provider.dart';
import '../../utilisateurs/screens/utilisateurs_screen.dart';

/// Menu « Plus » du personnel : gestion, compte et déconnexion.
class PlusScreen extends StatelessWidget {
  const PlusScreen({super.key});

  Future<void> _deconnexion(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: Text(
          auth.estAdmin
              ? 'Vous devrez saisir vos identifiants pour accéder de nouveau à la gestion de la salle.'
              : 'Vous devrez saisir vos identifiants pour accéder de nouveau à l’accueil de la réception.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexte).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexte).pop(true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (confirme != true || !context.mounted) return;

    context.read<MembresProvider>().reinitialiser();
    context.read<DashboardProvider>().reinitialiser();
    context.read<AlertesProvider>().reinitialiser();
    context.read<UtilisateursProvider>().reinitialiser();
    context.read<EspaceProvider>().reinitialiser();
    await context.read<AuthProvider>().deconnexion();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final utilisateur = auth.utilisateur;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Text(
              'MON ESPACE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primaire,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text('Plus', style: Theme.of(context).textTheme.headlineMedium),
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
              child: Row(
                children: [
                  AvatarMembre(
                    nomComplet: utilisateur?.nomComplet ?? 'GY',
                    taille: 60,
                    bordure: AppColors.primaire,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          utilisateur?.nomComplet ?? 'Utilisateur',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          utilisateur?.email ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 8),
                        BadgeStatut(
                          libelle: utilisateur?.role.libelle ?? '—',
                          couleur: AppColors.primaire,
                          icone: Icons.shield_outlined,
                          petit: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (auth.estAdmin) ...[
              const Text(
                'GESTION DE LA SALLE',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: AppColors.texteDesactive,
                ),
              ),
              const SizedBox(height: 10),
              AppCarte(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ElementMenu(
                      icone: Icons.card_membership_outlined,
                      titre: 'Formules d’abonnement',
                      sousTitre: 'Créer, modifier et consulter les tarifs',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PlansScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    _ElementMenu(
                      icone: Icons.history_rounded,
                      titre: 'Historique des accès',
                      sousTitre: 'Journal complet des passages et refus',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const HistoriqueAccesScreen(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    _ElementMenu(
                      icone: Icons.manage_accounts_outlined,
                      titre: 'Comptes utilisateurs',
                      sousTitre: 'Équipe, rôles et accès à l’application',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const UtilisateursScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            const Text(
              'APPLICATION',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
                color: AppColors.texteDesactive,
              ),
            ),
            const SizedBox(height: 10),
            AppCarte(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ElementMenu(
                    icone: Icons.info_outline_rounded,
                    titre: 'À propos de GOGYM',
                    sousTitre: 'Version 1.0.0 • Gestion de salle de sport',
                    onTap: () => _aPropos(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _deconnexion(context),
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
              'GOGYM • ${DateTime.now().year}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.texteDesactive),
            ),
          ],
        ),
      ),
    );
  }

  void _aPropos(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'GOGYM',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          gradient: AppColors.degradePrincipal,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.fitness_center_rounded, color: AppColors.fond),
      ),
      children: [
        const SizedBox(height: 10),
        Text(
          'Application de gestion de salle de sport et d’abonnements. '
          'Contrôle d’accès par QR code, suivi des membres et pilotage de l’activité.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
        ),
      ],
    );
  }
}

class _ElementMenu extends StatelessWidget {
  const _ElementMenu({
    required this.icone,
    required this.titre,
    required this.sousTitre,
    required this.onTap,
  });

  final IconData icone;
  final String titre;
  final String sousTitre;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaire.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icone, size: 20, color: AppColors.primaire),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    sousTitre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.texteDesactive,
              ),
          ],
        ),
      ),
    );
  }
}
