import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/etats.dart';
import '../../membres/widgets/carte_qr.dart';
import '../providers/espace_provider.dart';

/// Carte de membre numérique en plein écran, utilisable à l'accueil.
class MembreCarteScreen extends StatelessWidget {
  const MembreCarteScreen({super.key, required this.onRafraichir});

  final Future<void> Function() onRafraichir;

  @override
  Widget build(BuildContext context) {
    final espace = context.watch<EspaceProvider>().espace;
    if (espace == null) {
      return const Chargement(message: 'Chargement de votre carte…');
    }

    final membre = espace.membre;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: onRafraichir,
          color: AppColors.primaire,
          backgroundColor: AppColors.surface,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Text(
                'MA CARTE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaire,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                'Carte de membre',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Présentez cet écran au scanner de l’accueil.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              Center(
                child: CarteQr(membre: membre, fermeturePossible: false),
              ),
              const SizedBox(height: 20),
              AppCarte(
                couleur: AppColors.surfaceHaute,
                child: Column(
                  children: [
                    _conseil(
                      context,
                      Icons.brightness_high_outlined,
                      'Augmentez la luminosité de l’écran pour faciliter la lecture du QR code.',
                    ),
                    const SizedBox(height: 12),
                    _conseil(
                      context,
                      Icons.screen_rotation_outlined,
                      'Évitez les reflets et gardez le téléphone stable pendant le scan.',
                    ),
                    const SizedBox(height: 12),
                    _conseil(
                      context,
                      Icons.wifi_off_rounded,
                      'Le contrôle d’accès nécessite une connexion internet au moment du passage.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _conseil(BuildContext context, IconData icone, String texte) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 18, color: AppColors.primaire),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texte,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ),
      ],
    );
  }
}
