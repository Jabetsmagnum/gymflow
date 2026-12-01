import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/etats.dart';
import '../../acces/models/log_acces.dart';
import '../../auth/providers/auth_provider.dart';
import '../../membres/models/membre.dart';
import '../models/espace_membre.dart';
import '../providers/espace_provider.dart';

/// Accueil de l'espace membre : carte QR, abonnement en cours et activité.
class MembreAccueilScreen extends StatelessWidget {
  const MembreAccueilScreen({
    super.key,
    required this.onRafraichir,
    required this.onOuvrirCarte,
    required this.onOuvrirHistorique,
  });

  final Future<void> Function() onRafraichir;
  final VoidCallback onOuvrirCarte;
  final VoidCallback onOuvrirHistorique;

  @override
  Widget build(BuildContext context) {
    final espace = context.watch<EspaceProvider>().espace;
    if (espace == null) {
      return const Chargement(message: 'Chargement de votre espace…');
    }

    final membre = espace.membre;
    final abonnement = membre.abonnementActuel;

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
              _entete(context, membre),
              const SizedBox(height: 20),
              _carteBadge(context, membre, onOuvrirCarte),
              const SizedBox(height: 16),
              if (abonnement == null || !abonnement.estActif)
                _encartRenouvellement(context)
              else
                _carteAbonnement(context, abonnement),
              const SizedBox(height: 16),
              _statistiques(context, espace.statistiques),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Derniers passages',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: onOuvrirHistorique,
                    child: const Text('Tout voir'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _derniersPassages(context, espace.accesRecents.take(4).toList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _entete(BuildContext context, Membre membre) {
    final auth = context.watch<AuthProvider>();
    final prenom = membre.prenom.isNotEmpty
        ? membre.prenom
        : auth.utilisateur?.nomComplet.split(' ').first ?? '';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ESPACE MEMBRE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaire,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                'Bonjour $prenom',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 3),
              Text(
                'Votre salle, votre rythme.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AvatarMembre(
          nomComplet: membre.nomComplet,
          photoUrl: membre.photoUrl,
          taille: 52,
          bordure: AppColors.primaire,
        ),
      ],
    );
  }

  Widget _carteBadge(
    BuildContext context,
    Membre membre,
    VoidCallback onOuvrirCarte,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF24323F), Color(0xFF121A22)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaire.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaire.withValues(alpha: 0.12),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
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
                  size: 18,
                  color: AppColors.fond,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'MA CARTE GYMFLOW',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.texte,
                      ),
                ),
              ),
              BadgeStatut.membre(membre.statut.code, petit: true),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onOuvrirCarte,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: QrImageView(
                      data: membre.qrCodeToken,
                      size: 104,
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
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      membre.nomComplet,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      membre.matricule,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.texteSecondaire,
                            letterSpacing: 1.1,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      membre.planActuel?.nom ?? 'Aucune formule active',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primaire,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: onOuvrirCarte,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 44),
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                      icon: const Icon(Icons.fullscreen_rounded, size: 16),
                      label: const Text('Agrandir le QR'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Présentez ce QR code au scanner de l’accueil pour enregistrer votre passage.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.texteDesactive,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }

  Widget _carteAbonnement(BuildContext context, AbonnementResume abonnement) {
    final couleur = couleurJoursRestants(abonnement.joursRestants);

    return AppCarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Abonnement en cours',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              BadgeStatut.abonnement(abonnement.statut, petit: true),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Jauge(
                valeur: abonnement.progression,
                couleur: couleur,
                jours: abonnement.joursRestants,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      abonnement.planNom,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Du ${formatDate(abonnement.dateDebut?.toIso8601String())} '
                      'au ${formatDate(abonnement.dateFin?.toIso8601String())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 14,
                          color: couleur,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            texteJoursRestants(abonnement.joursRestants),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: couleur,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _encartRenouvellement(BuildContext context) {
    return AppCarte(
      couleur: AppColors.avertissement.withValues(alpha: 0.08),
      bordure: AppColors.avertissement.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.avertissement.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.event_busy_outlined,
              color: AppColors.avertissement,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aucun abonnement actif',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Rendez-vous à l’accueil pour renouveler votre abonnement et réactiver votre accès à la salle.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.4,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statistiques(BuildContext context, StatistiquesMembre statistiques) {
    return Row(
      children: [
        Expanded(
          child: _TuileStatistique(
            icone: Icons.login_rounded,
            valeur: formatNombre(statistiques.totalPassages),
            libelle: 'passages au total',
            couleur: AppColors.info,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TuileStatistique(
            icone: Icons.calendar_month_outlined,
            valeur: formatNombre(statistiques.passagesMois),
            libelle: 'passages ce mois',
            couleur: AppColors.succes,
          ),
        ),
      ],
    );
  }

  Widget _derniersPassages(BuildContext context, List<LogAcces> passages) {
    if (passages.isEmpty) {
      return AppCarte(
        child: Row(
          children: [
            const Icon(
              Icons.history_toggle_off_rounded,
              color: AppColors.texteDesactive,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Aucun passage enregistré. Votre première visite apparaîtra ici.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      );
    }

    return AppCarte(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: passages.map((passage) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (passage.autorise
                            ? AppColors.succes
                            : AppColors.danger)
                        .withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    passage.autorise
                        ? Icons.check_rounded
                        : Icons.close_rounded,
                    size: 18,
                    color: passage.autorise
                        ? AppColors.succes
                        : AppColors.danger,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passage.autorise ? 'Passage validé' : 'Passage refusé',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (passage.motifRefus != null)
                        Text(
                          passage.motifRefus!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                    ],
                  ),
                ),
                Text(
                  formatDateHeure(
                    passage.dateHeurePassage?.toIso8601String(),
                  ),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Jauge extends StatelessWidget {
  const _Jauge({
    required this.valeur,
    required this.couleur,
    required this.jours,
  });

  final double valeur;
  final Color couleur;
  final int jours;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      height: 86,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 86,
            height: 86,
            child: CircularProgressIndicator(
              value: valeur.clamp(0.0, 1.0),
              strokeWidth: 8,
              backgroundColor: AppColors.surfaceHaute,
              color: couleur,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$jours',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: couleur,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                jours <= 1 ? 'jour' : 'jours',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 9.5,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TuileStatistique extends StatelessWidget {
  const _TuileStatistique({
    required this.icone,
    required this.valeur,
    required this.libelle,
    required this.couleur,
  });

  final IconData icone;
  final String valeur;
  final String libelle;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return AppCarte(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icone, size: 19, color: couleur),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valeur,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  libelle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 9.5,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
