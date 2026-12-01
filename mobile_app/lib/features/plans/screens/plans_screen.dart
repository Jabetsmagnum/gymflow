import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/plan_abonnement.dart';
import '../providers/plans_provider.dart';
import 'plan_form_screen.dart';

/// Catalogue des formules : consultation pour le staff, gestion pour l'ADMIN.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PlansProvider>();
      if (provider.plans.isEmpty) provider.charger();
    });
  }

  Future<void> _rafraichir() async {
    await context.read<PlansProvider>().charger(silencieux: true);
  }

  Future<void> _ouvrirFormulaire({PlanAbonnement? plan}) async {
    final enregistre = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => PlanFormScreen(plan: plan)));
    if (!mounted || enregistre != true) return;
    await context.read<PlansProvider>().charger(silencieux: true);
  }

  Future<void> _supprimer(PlanAbonnement plan) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: const Text('Supprimer cette formule ?'),
        content: Text(
          'La formule « ${plan.nom} » sera définitivement supprimée. '
          'Les formules déjà utilisées par des abonnements ne peuvent pas être supprimées.',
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
    final erreur = await context.read<PlansProvider>().supprimer(plan.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(erreur ?? 'Formule supprimée.'),
        backgroundColor: erreur == null
            ? AppColors.surfaceHaute
            : AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlansProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Formules d’abonnement'),
        actions: [
          if (auth.estAdmin)
            IconButton(
              tooltip: 'Nouvelle formule',
              onPressed: () => _ouvrirFormulaire(),
              icon: const Icon(Icons.add_rounded),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _rafraichir,
          color: AppColors.primaire,
          backgroundColor: AppColors.surface,
          child: _contenu(context, provider, auth),
        ),
      ),
      floatingActionButton: auth.estAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _ouvrirFormulaire(),
              backgroundColor: AppColors.primaire,
              foregroundColor: AppColors.fond,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nouvelle formule'),
            )
          : null,
    );
  }

  Widget _contenu(
    BuildContext context,
    PlansProvider provider,
    AuthProvider auth,
  ) {
    if (provider.chargement && provider.plans.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 140),
          Chargement(message: 'Chargement des formules…'),
        ],
      );
    }

    if (provider.erreur != null && provider.plans.isEmpty) {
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

    if (provider.plans.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 40),
          EtatVide(
            icone: Icons.card_membership_outlined,
            titre: 'Aucune formule',
            message: 'Créez vos formules (mensuelle, trimestrielle, annuelle…) pour permettre les souscriptions.',
            libelleAction: auth.estAdmin ? 'Créer une formule' : null,
            onAction: auth.estAdmin ? () => _ouvrirFormulaire() : null,
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      children: [
        Text(
          pluriel(
            provider.plans.length,
            'formule disponible',
            'formules disponibles',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ...provider.plans.map(
          (plan) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CarteFormule(
              plan: plan,
              admin: auth.estAdmin,
              onModifier: () => _ouvrirFormulaire(plan: plan),
              onSupprimer: () => _supprimer(plan),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (!auth.estAdmin)
          AppCarte(
            couleur: AppColors.surfaceHaute,
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.texteSecondaire,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Seul un administrateur peut créer ou modifier les formules.',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CarteFormule extends StatelessWidget {
  const _CarteFormule({
    required this.plan,
    required this.admin,
    required this.onModifier,
    required this.onSupprimer,
  });

  final PlanAbonnement plan;
  final bool admin;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    return AppCarte(
      onTap: admin ? onModifier : null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaire.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.card_membership_outlined,
                  color: AppColors.primaire,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.nom,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      plan.dureeLibelle,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (admin)
                PopupMenuButton<String>(
                  tooltip: 'Actions',
                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                  onSelected: (action) {
                    if (action == 'modifier') onModifier();
                    if (action == 'supprimer') onSupprimer();
                  },
                  itemBuilder: (contexte) => const [
                    PopupMenuItem(
                      value: 'modifier',
                      height: 44,
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 19),
                          SizedBox(width: 10),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'supprimer',
                      height: 44,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppColors.danger,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Supprimer',
                            style: TextStyle(color: AppColors.danger),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (plan.description != null && plan.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              plan.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                formatMontant(plan.prix),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 21,
                  color: AppColors.primaire,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  '/ ${plan.dureeLibelle}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const Spacer(),
              BadgeStatut(
                libelle: pluriel(plan.nombreAbonnes, 'abonné'),
                couleur: AppColors.info,
                icone: Icons.groups_outlined,
                petit: true,
              ),
            ],
          ),
          if (plan.accesIllimite) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.all_inclusive_rounded,
                  size: 15,
                  color: AppColors.succes,
                ),
                const SizedBox(width: 5),
                Text(
                  'Accès illimité à la salle',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.succes),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
