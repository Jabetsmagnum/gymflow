import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/boutons.dart';
import '../../../core/widgets/entetes.dart';
import '../../../core/widgets/etats.dart';
import '../../abonnements/models/abonnement.dart';
import '../../abonnements/screens/abonnement_form_screen.dart';
import '../../abonnements/services/pdf_recu.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/membre.dart';
import '../providers/membres_provider.dart';
import '../services/pdf_carte_membre.dart';
import '../widgets/carte_qr.dart';
import 'membre_form_screen.dart';

/// Fiche complète d'un membre : identité, abonnement, historique et actions.
class MembreDetailScreen extends StatefulWidget {
  const MembreDetailScreen({super.key, required this.membreId});

  final String membreId;

  @override
  State<MembreDetailScreen> createState() => _MembreDetailScreenState();
}

class _MembreDetailScreenState extends State<MembreDetailScreen> {
  bool _actionEnCours = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MembresProvider>().chargerDetail(widget.membreId);
    });
  }

  Future<void> _rafraichir() async {
    await context.read<MembresProvider>().chargerDetail(widget.membreId);
  }

  void _message(String texte, {bool erreur = false, SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texte),
        backgroundColor: erreur ? AppColors.danger : AppColors.surfaceHaute,
        action: action,
      ),
    );
  }

  Future<void> _ouvrirSouscription(
    Membre membre, {
    Abonnement? renouvellement,
  }) async {
    final abonnement = await Navigator.of(context).push<Abonnement>(
      MaterialPageRoute(
        builder: (_) => AbonnementFormScreen(
          membre: membre,
          abonnementARenouveler: renouvellement,
        ),
      ),
    );

    if (!mounted || abonnement == null) return;
    await context.read<MembresProvider>().chargerDetail(membre.id);
    if (!mounted) return;

    final membreAJour =
        context.read<MembresProvider>().membreSelectionne ?? membre;
    final auth = context.read<AuthProvider>();
    if (auth.membre?.id == membreAJour.id) {
      auth.mettreAJourMembre(membreAJour);
    }

    _message(
      'Abonnement enregistré avec succès.',
      action: SnackBarAction(
        label: 'Reçu PDF',
        onPressed: () => _partagerRecu(membreAJour, abonnement),
      ),
    );
  }

  Future<void> _modifier(Membre membre) async {
    final modifie = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MembreFormScreen(membre: membre)),
    );
    if (!mounted || modifie != true) return;
    await context.read<MembresProvider>().chargerDetail(membre.id);
    if (!mounted) return;
    final membreAJour = context.read<MembresProvider>().membreSelectionne;
    if (membreAJour != null) {
      final auth = context.read<AuthProvider>();
      if (auth.membre?.id == membreAJour.id) {
        auth.mettreAJourMembre(membreAJour);
      }
    }
    _message('Fiche mise à jour.');
  }

  Future<void> _changerStatut(Membre membre) async {
    final suspension = membre.statut != StatutMembre.suspendu;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: Text(
          suspension ? 'Suspendre ce membre ?' : 'Réactiver ce membre ?',
        ),
        content: Text(
          suspension
              ? 'L’accès à la salle sera immédiatement bloqué. L’abonnement reste enregistré.'
              : 'Le membre pourra de nouveau accéder à la salle si son abonnement est valide.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexte).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexte).pop(true),
            child: Text(suspension ? 'Suspendre' : 'Réactiver'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) return;
    setState(() => _actionEnCours = true);
    final succes = await context.read<MembresProvider>().changerStatut(
      membre.id,
      suspension ? 'SUSPENDU' : 'ACTIF',
    );
    if (!mounted) return;
    setState(() => _actionEnCours = false);

    if (succes) {
      _message(suspension ? 'Membre suspendu.' : 'Membre réactivé.');
    } else {
      _message(
        context.read<MembresProvider>().erreurDetail ??
            'Impossible de modifier le statut.',
        erreur: true,
      );
    }
  }

  Future<void> _supprimer(Membre membre) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: const Text('Supprimer ce membre ?'),
        content: Text(
          'La fiche de ${membre.nomComplet}, ses abonnements et ses passages seront définitivement supprimés. '
          'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexte).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(contexte).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) return;
    setState(() => _actionEnCours = true);
    final erreur = await context.read<MembresProvider>().supprimer(membre.id);
    if (!mounted) return;
    setState(() => _actionEnCours = false);

    if (erreur == null) {
      Navigator.of(context).pop(true);
    } else {
      _message(erreur, erreur: true);
    }
  }

  Future<void> _partagerCarte(Membre membre) async {
    try {
      await partagerCarteMembrePdf(membre: membre);
    } catch (_) {
      _message('Impossible de générer la carte PDF.', erreur: true);
    }
  }

  Future<void> _partagerRecu(Membre membre, Abonnement abonnement) async {
    try {
      await partagerRecuAbonnement(
        membre: membre,
        abonnement: abonnement,
        enregistrePar: context.read<AuthProvider>().utilisateur?.nomComplet,
      );
    } catch (_) {
      _message('Impossible de générer le reçu PDF.', erreur: true);
    }
  }

  Future<void> _copier(String valeur, String libelle) async {
    await Clipboard.setData(ClipboardData(text: valeur));
    _message('$libelle copié.');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MembresProvider>();
    final membre = provider.membreSelectionne;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fiche membre'),
        actions: [
          if (membre != null)
            PopupMenuButton<String>(
              tooltip: 'Actions',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (action) {
                switch (action) {
                  case 'modifier':
                    _modifier(membre);
                  case 'qr':
                    afficherCarteQr(context, membre: membre);
                  case 'carte':
                    _partagerCarte(membre);
                  case 'statut':
                    _changerStatut(membre);
                  case 'supprimer':
                    _supprimer(membre);
                }
              },
              itemBuilder: (contexte) => [
                if (auth.estAdmin)
                  _elementMenu(
                    valeur: 'modifier',
                    icone: Icons.edit_outlined,
                    libelle: 'Modifier la fiche',
                  ),
                _elementMenu(
                  valeur: 'qr',
                  icone: Icons.qr_code_2_rounded,
                  libelle: 'Afficher la carte QR',
                ),
                _elementMenu(
                  valeur: 'carte',
                  icone: Icons.picture_as_pdf_outlined,
                  libelle: 'Exporter la carte PDF',
                ),
                if (auth.estAdmin)
                  _elementMenu(
                    valeur: 'statut',
                    icone: membre.statut == StatutMembre.suspendu
                        ? Icons.play_circle_outline_rounded
                        : Icons.pause_circle_outline_rounded,
                    libelle: membre.statut == StatutMembre.suspendu
                        ? 'Réactiver le membre'
                        : 'Suspendre le membre',
                  ),
                if (auth.estAdmin)
                  _elementMenu(
                    valeur: 'supprimer',
                    icone: Icons.delete_outline_rounded,
                    libelle: 'Supprimer',
                    danger: true,
                  ),
              ],
            ),
        ],
      ),
      body: SafeArea(top: false, child: _contenu(context, provider, membre)),
    );
  }

  Widget _contenu(
    BuildContext context,
    MembresProvider provider,
    Membre? membre,
  ) {
    final auth = context.watch<AuthProvider>();

    if (provider.chargementDetail && membre == null) {
      return const Chargement(message: 'Chargement de la fiche…');
    }

    if (provider.erreurDetail != null && membre == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 60),
            BandeauErreur(
              message: provider.erreurDetail!,
              onReessayer: _rafraichir,
            ),
          ],
        ),
      );
    }

    if (membre == null) {
      return const EtatVide(
        icone: Icons.person_off_outlined,
        titre: 'Membre introuvable',
        message: 'Cette fiche a peut-être été supprimée.',
      );
    }

    final abonnementActif = membre.abonnementActuel;
    final abonnements = provider.abonnements;
    final dernierAbonnement = abonnements.isEmpty ? null : abonnements.first;
    final abonnementRenouvelable = abonnementActif?.estActif == true
        ? abonnements.firstWhere(
            (element) => element.id == abonnementActif?.id,
            orElse: () => abonnements.first,
          )
        : dernierAbonnement;

    return RefreshIndicator(
      onRefresh: _rafraichir,
      color: AppColors.primaire,
      backgroundColor: AppColors.surface,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _carteIdentite(context, membre),
          const SizedBox(height: 18),
          _carteAbonnement(
            context,
            membre,
            abonnementActif,
            abonnementRenouvelable,
          ),
          const SizedBox(height: 20),
          if (auth.estAdmin) ...[
            Row(
              children: [
                Expanded(
                  child: BoutonChargement(
                    libelle: 'Modifier',
                    icone: Icons.edit_outlined,
                    secondaire: true,
                    compact: true,
                    onPressed: _actionEnCours ? null : () => _modifier(membre),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BoutonChargement(
                    libelle: membre.statut == StatutMembre.suspendu
                        ? 'Réactiver'
                        : 'Suspendre',
                    icone: membre.statut == StatutMembre.suspendu
                        ? Icons.play_circle_outline_rounded
                        : Icons.pause_circle_outline_rounded,
                    secondaire: true,
                    compact: true,
                    chargement: _actionEnCours,
                    onPressed: () => _changerStatut(membre),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          EnteteSection(
            titre: 'Historique des abonnements',
            sousTitre: pluriel(abonnements.length, 'souscription'),
          ),
          if (abonnements.isEmpty)
            AppCarte(
              child: Text(
                'Aucun abonnement enregistré pour ce membre.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            ...abonnements.map(
              (abonnement) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CarteAbonnementHistorique(
                  abonnement: abonnement,
                  onRecu: () => _partagerRecu(membre, abonnement),
                  onRenouveler: () =>
                      _ouvrirSouscription(membre, renouvellement: abonnement),
                ),
              ),
            ),
          const SizedBox(height: 14),
          const EnteteSection(
            titre: 'Derniers passages',
            sousTitre: '15 derniers contrôles d’accès',
          ),
          if (provider.accesRecents.isEmpty)
            AppCarte(
              child: Text(
                'Aucun passage enregistré.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            AppCarte(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: provider.accesRecents.map((passage) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color:
                                (passage.autorise
                                        ? AppColors.succes
                                        : AppColors.danger)
                                    .withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            passage.autorise
                                ? Icons.login_rounded
                                : Icons.block_rounded,
                            size: 17,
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
                                passage.autorise
                                    ? 'Accès autorisé'
                                    : 'Accès refusé',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                passage.motifRefus ?? 'Entrée validée',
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
            ),
        ],
      ),
    );
  }

  Widget _carteIdentite(BuildContext context, Membre membre) {
    final couleur = switch (membre.statut) {
      StatutMembre.actif => AppColors.succes,
      StatutMembre.suspendu => AppColors.danger,
      StatutMembre.expire => AppColors.avertissement,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E2A36), Color(0xFF121A22)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: couleur.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarMembre(
                nomComplet: membre.nomComplet,
                photoUrl: membre.photoUrl,
                taille: 72,
                bordure: couleur,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      membre.nomComplet,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontSize: 21),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          membre.matricule,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.texteSecondaire,
                                letterSpacing: 0.6,
                              ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _copier(membre.matricule, 'Matricule'),
                          borderRadius: BorderRadius.circular(6),
                          child: const Padding(
                            padding: EdgeInsets.all(3),
                            child: Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: AppColors.texteDesactive,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    BadgeStatut.membre(membre.statut.code),
                  ],
                ),
              ),
              BoutonIcone(
                icone: Icons.qr_code_2_rounded,
                infoBulle: 'Carte QR',
                couleur: AppColors.primaire,
                onPressed: () => afficherCarteQr(context, membre: membre),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.fond.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _ligneContact(
                  context,
                  Icons.phone_outlined,
                  membre.telephone,
                  onTap: () => _copier(membre.telephone, 'Téléphone'),
                ),
                if (membre.email != null && membre.email!.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  _ligneContact(
                    context,
                    Icons.alternate_email_rounded,
                    membre.email!,
                    onTap: () => _copier(membre.email!, 'Email'),
                  ),
                ],
                const SizedBox(height: 9),
                _ligneContact(
                  context,
                  Icons.event_outlined,
                  'Inscrit le ${formatDate(membre.dateInscription?.toIso8601String())}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ligneContact(
    BuildContext context,
    IconData icone,
    String texte, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Icon(icone, size: 16, color: AppColors.texteSecondaire),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              texte,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.texte),
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.copy_rounded,
              size: 13,
              color: AppColors.texteDesactive,
            ),
        ],
      ),
    );
  }

  Widget _carteAbonnement(
    BuildContext context,
    Membre membre,
    AbonnementResume? actif,
    Abonnement? renouvelable,
  ) {
    if (actif == null || !actif.estActif) {
      return AppCarte(
        couleur: AppColors.avertissement.withValues(alpha: 0.07),
        bordure: AppColors.avertissement.withValues(alpha: 0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.card_membership_outlined,
                  color: AppColors.avertissement,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aucun abonnement actif',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Enregistrez une souscription pour autoriser l’accès à la salle.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            BoutonChargement(
              libelle: 'Souscrire un abonnement',
              icone: Icons.add_card_rounded,
              compact: true,
              onPressed: () =>
                  _ouvrirSouscription(membre, renouvellement: renouvelable),
            ),
          ],
        ),
      );
    }

    final jours = actif.joursRestants;
    final couleur = couleurJoursRestants(jours);

    return AppCarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Abonnement en cours',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              BadgeStatut.abonnement(actif.statut, petit: true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      actif.planNom,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatDate(actif.dateDebut?.toIso8601String())} → ${formatDate(actif.dateFin?.toIso8601String())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$jours',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(color: couleur, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    jours <= 1 ? 'jour restant' : 'jours restants',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: actif.progression,
              minHeight: 8,
              backgroundColor: AppColors.surfaceHaute,
              color: couleur,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: BoutonChargement(
                  libelle: 'Renouveler',
                  icone: Icons.autorenew_rounded,
                  compact: true,
                  onPressed: () =>
                      _ouvrirSouscription(membre, renouvellement: renouvelable),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BoutonChargement(
                  libelle: 'Reçu PDF',
                  icone: Icons.picture_as_pdf_outlined,
                  secondaire: true,
                  compact: true,
                  onPressed: renouvelable == null
                      ? null
                      : () => _partagerRecu(membre, renouvelable),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

PopupMenuItem<String> _elementMenu({
  required String valeur,
  required IconData icone,
  required String libelle,
  bool danger = false,
}) {
  final couleur = danger ? AppColors.danger : AppColors.texte;
  return PopupMenuItem<String>(
    value: valeur,
    height: 46,
    child: Row(
      children: [
        Icon(icone, size: 20, color: couleur),
        const SizedBox(width: 12),
        Text(libelle, style: TextStyle(color: couleur, fontSize: 13.5)),
      ],
    ),
  );
}

class _CarteAbonnementHistorique extends StatelessWidget {
  const _CarteAbonnementHistorique({
    required this.abonnement,
    required this.onRecu,
    required this.onRenouveler,
  });

  final Abonnement abonnement;
  final VoidCallback onRecu;
  final VoidCallback onRenouveler;

  @override
  Widget build(BuildContext context) {
    return AppCarte(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  abonnement.planNom,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              BadgeStatut.abonnement(abonnement.statut, petit: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${formatDate(abonnement.dateDebut?.toIso8601String())} → ${formatDate(abonnement.dateFin?.toIso8601String())}  •  ${formatMontant(abonnement.montantPaye)}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.texteSecondaire),
          ),
          const SizedBox(height: 4),
          Text(
            '${libelleModePaiement(abonnement.modePaiement)}  •  ${abonnement.dureeJours} jours'
            '${abonnement.enregistreParNom == null ? '' : '  •  par ${abonnement.enregistreParNom}'}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onRecu,
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                label: const Text('Reçu'),
              ),
              TextButton.icon(
                onPressed: onRenouveler,
                icon: const Icon(Icons.autorenew_rounded, size: 16),
                label: const Text('Renouveler'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
