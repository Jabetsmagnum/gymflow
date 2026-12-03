import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_carte.dart';
import '../../acces/screens/scanner_screen.dart';
import '../../auth/providers/auth_provider.dart';

/// Accueil de la réception : accès direct au contrôle de présence.
class ReceptionAccueilScreen extends StatelessWidget {
  const ReceptionAccueilScreen({super.key});

  Future<void> _ouvrirScanner(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final nom = auth.utilisateur?.nomComplet.trim() ?? '';
    final affichage = nom.isEmpty ? 'Réception' : nom;
    final date = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now());
    final dateFormatee = date.isEmpty
        ? date
        : '${date[0].toUpperCase()}${date.substring(1)}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              'ACCUEIL',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primaire,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Bonjour $affichage',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              dateFormatee,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.texteSecondaire),
            ),
            const SizedBox(height: 24),
            AppCarte(
              padding: const EdgeInsets.all(20),
              bordure: AppColors.primaire.withValues(alpha: 0.35),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: AppColors.degradePrincipal,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaire.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 38,
                      color: AppColors.fond,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Contrôle de présence',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Scannez le QR code du membre ou saisissez son matricule pour vérifier son accès à la salle.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _ouvrirScanner(context),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: const Text('Scanner un badge'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCarte(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.succes.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 20,
                      color: AppColors.succes,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Inscription et abonnement',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Ouvrez l\'onglet Membres pour créer la fiche d\'un client, puis souscrire ou renouveler son abonnement.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCarte(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.badge_outlined,
                      size: 20,
                      color: AppColors.info,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saisie manuelle',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Si le QR code est illisible, utilisez le matricule inscrit sur la carte du membre depuis le scanner.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
