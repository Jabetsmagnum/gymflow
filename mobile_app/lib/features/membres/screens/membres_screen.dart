import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../models/membre.dart';
import '../providers/membres_provider.dart';
import 'membre_detail_screen.dart';
import 'membre_form_screen.dart';

/// Annuaire des membres avec recherche, filtres et pagination.
class MembresScreen extends StatefulWidget {
  const MembresScreen({super.key});

  @override
  State<MembresScreen> createState() => _MembresScreenState();
}

class _MembresScreenState extends State<MembresScreen> {
  final _recherche = TextEditingController();
  final _defilement = ScrollController();
  Timer? _antiRebond;

  static const _filtres = <({String? valeur, String libelle})>[
    (valeur: null, libelle: 'Tous'),
    (valeur: 'ACTIF', libelle: 'Actifs'),
    (valeur: 'BIENTOT_EXPIRE', libelle: 'Bientôt expirés'),
    (valeur: 'EXPIRE', libelle: 'Expirés'),
    (valeur: 'SUSPENDU', libelle: 'Suspendus'),
  ];

  @override
  void initState() {
    super.initState();
    _defilement.addListener(_surDefilement);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MembresProvider>();
      if (provider.membres.isEmpty) provider.charger();
    });
  }

  @override
  void dispose() {
    _antiRebond?.cancel();
    _recherche.dispose();
    _defilement.dispose();
    super.dispose();
  }

  void _surDefilement() {
    if (!_defilement.hasClients) return;
    if (_defilement.position.pixels >=
        _defilement.position.maxScrollExtent - 260) {
      context.read<MembresProvider>().chargerPlus();
    }
  }

  void _rechercher(String valeur) {
    _antiRebond?.cancel();
    _antiRebond = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final provider = context.read<MembresProvider>();
      provider.definirRecherche(valeur);
      provider.charger();
    });
  }

  Future<void> _rafraichir() async {
    await context.read<MembresProvider>().charger();
  }

  Future<void> _ouvrirDetail(Membre membre) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MembreDetailScreen(membreId: membre.id),
      ),
    );
    if (!mounted) return;
    await context.read<MembresProvider>().charger();
  }

  Future<void> _ouvrirCreation() async {
    final cree = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const MembreFormScreen()),
    );
    if (!mounted) return;
    if (cree == true) {
      await context.read<MembresProvider>().charger();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MembresProvider>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ouvrirCreation,
        backgroundColor: AppColors.primaire,
        foregroundColor: AppColors.fond,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Nouveau membre'),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ANNUAIRE',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.primaire,
                                letterSpacing: 1.6,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Membres',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHaute,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.bordure),
                    ),
                    child: Column(
                      children: [
                        Text(
                          formatNombre(provider.total),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          'inscrits',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: ChampRecherche(
                controleur: _recherche,
                indice: 'Nom, matricule ou téléphone',
                onChanged: _rechercher,
                onEffacer: () {
                  _recherche.clear();
                  _rechercher('');
                  setState(() {});
                },
              ),
            ),
            SizedBox(
              height: 54,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                scrollDirection: Axis.horizontal,
                itemCount: _filtres.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (contexte, index) {
                  final filtre = _filtres[index];
                  final selectionne = provider.statut == filtre.valeur;
                  return ChoiceChip(
                    label: Text(filtre.libelle),
                    selected: selectionne,
                    onSelected: (_) {
                      context.read<MembresProvider>().definirStatut(filtre.valeur);
                    },
                  );
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _rafraichir,
                color: AppColors.primaire,
                backgroundColor: AppColors.surface,
                child: _contenu(context, provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contenu(BuildContext context, MembresProvider provider) {
    if (provider.chargement && provider.membres.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Chargement(message: 'Chargement des membres…'),
        ],
      );
    }

    if (provider.erreur != null && provider.membres.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 80),
          BandeauErreur(
            message: provider.erreur!,
            onReessayer: () => provider.charger(),
          ),
        ],
      );
    }

    if (provider.membres.isEmpty) {
      final rechercheActive = provider.recherche.isNotEmpty || provider.statut != null;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 40),
          EtatVide(
            icone: rechercheActive
                ? Icons.search_off_rounded
                : Icons.groups_outlined,
            titre: rechercheActive ? 'Aucun résultat' : 'Aucun membre inscrit',
            message: rechercheActive
                ? 'Aucun membre ne correspond à votre recherche. Modifiez les filtres ou le texte saisi.'
                : 'Commencez par enregistrer votre premier membre pour gérer ses abonnements.',
            libelleAction: rechercheActive ? 'Réinitialiser' : 'Ajouter un membre',
            onAction: rechercheActive
                ? () {
                    _recherche.clear();
                    context.read<MembresProvider>().definirRecherche('');
                    context.read<MembresProvider>().definirStatut(null);
                  }
                : _ouvrirCreation,
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _defilement,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
      itemCount: provider.membres.length + (provider.aPageSuivante ? 1 : 0),
      itemBuilder: (contexte, index) {
        if (index >= provider.membres.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ),
          );
        }

        final membre = provider.membres[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _TuileMembre(
            membre: membre,
            onTap: () => _ouvrirDetail(membre),
          ),
        );
      },
    );
  }
}

class _TuileMembre extends StatelessWidget {
  const _TuileMembre({required this.membre, required this.onTap});

  final Membre membre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final jours = membre.abonnementActuel?.joursRestants;
    final couleurJours = couleurJoursRestants(jours);

    return AppCarte(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          AvatarMembre(
            nomComplet: membre.nomComplet,
            photoUrl: membre.photoUrl,
            taille: 52,
            bordure: couleurJours.withValues(alpha: 0.45),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        membre.nomComplet,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    BadgeStatut.membre(membre.statut.code, petit: true),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${membre.matricule}  •  ${membre.telephone}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.card_membership_outlined,
                      size: 14,
                      color: AppColors.texteSecondaire,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        membre.planActuel?.nom ?? 'Aucune formule',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.texteSecondaire,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      texteJoursRestants(jours),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: couleurJours,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.texteDesactive,
            size: 20,
          ),
        ],
      ),
    );
  }
}
