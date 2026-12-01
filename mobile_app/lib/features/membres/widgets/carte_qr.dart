import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../models/membre.dart';
import '../services/pdf_carte_membre.dart';

/// Affiche la carte de membre numérique en plein écran.
Future<void> afficherCarteQr(
  BuildContext context, {
  required Membre membre,
  bool fermeturePossible = true,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (contexte) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: CarteQr(membre: membre, fermeturePossible: fermeturePossible),
      ),
    ),
  );
}

class CarteQr extends StatelessWidget {
  const CarteQr({
    super.key,
    required this.membre,
    this.fermeturePossible = true,
  });

  final Membre membre;
  final bool fermeturePossible;

  Future<void> _exporterPdf(BuildContext context) async {
    final messager = ScaffoldMessenger.of(context);
    try {
      await partagerCarteMembrePdf(membre: membre);
    } catch (_) {
      messager.showSnackBar(
        const SnackBar(
          content: Text('Impossible de générer la carte PDF.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final abonnement = membre.abonnementActuel;
    final expire = !membre.abonnementValide || membre.statut != StatutMembre.actif;

    return Container(
      constraints: const BoxConstraints(maxWidth: 380),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2530), Color(0xFF0B0F14)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primaire.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaire.withValues(alpha: 0.18),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: AppColors.degradePrincipal,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.fitness_center_rounded,
                    size: 19,
                    color: AppColors.fond,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GOGYM',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              letterSpacing: 2,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        'Carte de membre numérique',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                if (fermeturePossible)
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.texteSecondaire),
                  ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                QrImageView(
                  data: membre.qrCodeToken,
                  size: 210,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF0B0F14),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF0B0F14),
                  ),
                  semanticsLabel: 'QR code de ${membre.nomComplet}',
                ),
                const SizedBox(height: 6),
                Text(
                  membre.matricule,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: Color(0xFF0B0F14),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                Text(
                  membre.nomComplet,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  abonnement?.planNom ?? 'Aucun abonnement',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.texteSecondaire,
                      ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: (expire ? AppColors.danger : AppColors.succes)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: (expire ? AppColors.danger : AppColors.succes)
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    expire
                        ? 'Abonnement non valide'
                        : 'Valide jusqu’au ${formatDate(abonnement?.dateFin?.toIso8601String())}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: expire ? AppColors.danger : AppColors.succes,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Présentez ce QR code au scanner de l’accueil. Augmentez la luminosité de l’écran si nécessaire.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.texteDesactive,
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _exporterPdf(context),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Exporter la carte en PDF'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
