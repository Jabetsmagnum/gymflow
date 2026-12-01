import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/utilisateur.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/champs.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/utilisateurs_provider.dart';
import 'utilisateur_form_screen.dart';

/// Gestion des comptes du personnel et des membres (ADMIN).
class UtilisateursScreen extends StatefulWidget {
  const UtilisateursScreen({super.key});

  @override
  State<UtilisateursScreen> createState() => _UtilisateursScreenState();
}

class _UtilisateursScreenState extends State<UtilisateursScreen> {
  final _recherche = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<UtilisateursProvider>();
      if (provider.utilisateurs.isEmpty) provider.charger();
    });
  }

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _ouvrirFormulaire({Utilisateur? utilisateur}) async {
    final enregistre = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UtilisateurFormScreen(utilisateur: utilisateur),
      ),
    );
    if (!mounted || enregistre != true) return;
    await context.read<UtilisateursProvider>().charger(silencieux: true);
  }

  Future<void> _basculerActif(Utilisateur utilisateur) async {
    final desactivation = utilisateur.actif;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: Text(desactivation ? 'Désactiver ce compte ?' : 'Réactiver ce compte ?'),
        content: Text(
          desactivation
              ? '${utilisateur.nomComplet} ne pourra plus se connecter. Les données historiques sont conservées.'
              : '${utilisateur.nomComplet} pourra de nouveau se connecter avec ses identifiants.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexte).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexte).pop(true),
            child: Text(desactivation ? 'Désactiver' : 'Réactiver'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) return;
    final resultat = await context
        .read<UtilisateursProvider>()
        .modifier(utilisateur.id, {'actif': !utilisateur.actif});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resultat != null
              ? (desactivation ? 'Compte désactivé.' : 'Compte réactivé.')
              : (context.read<UtilisateursProvider>().erreur ??
                  'Impossible de modifier le compte.'),
        ),
        backgroundColor: resultat != null ? AppColors.surfaceHaute : AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UtilisateursProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comptes utilisateurs'),
        actions: [
          IconButton(
            tooltip: 'Nouveau compte',
            onPressed: () => _ouvrirFormulaire(),
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: ChampRecherche(
                controleur: _recherche,
                indice: 'Nom ou adresse email',
                onChanged: (valeur) {
                  context.read<UtilisateursProvider>().definirRecherche(valeur);
                  setState(() {});
                },
                onEffacer: () {
                  _recherche.clear();
                  context.read<UtilisateursProvider>().definirRecherche('');
                  setState(() {});
                },
              ),
            ),
            SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                children: [
                  _filtre(provider, null, 'Tous'),
                  const SizedBox(width: 8),
                  _filtre(provider, 'ADMIN', 'Administrateurs'),
                  const SizedBox(width: 8),
                  _filtre(provider, 'RECEPTIONNISTE', 'Réception'),
                  const SizedBox(width: 8),
                  _filtre(provider, 'MEMBRE', 'Membres'),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.charger(),
                color: AppColors.primaire,
                backgroundColor: AppColors.surface,
                child: _contenu(context, provider, auth),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: AppColors.primaire,
        foregroundColor: AppColors.fond,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Nouveau compte'),
      ),
    );
  }

  Widget _filtre(UtilisateursProvider provider, String? role, String libelle) {
    return ChoiceChip(
      label: Text(libelle),
      selected: provider.filtreRole == role,
      onSelected: (_) => provider.definirRole(role),
    );
  }

  Widget _contenu(
    BuildContext context,
    UtilisateursProvider provider,
    AuthProvider auth,
  ) {
    if (provider.chargement && provider.utilisateurs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Chargement(message: 'Chargement des comptes…'),
        ],
      );
    }

    if (provider.erreur != null && provider.utilisateurs.isEmpty) {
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

    if (provider.utilisateurs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 30),
          EtatVide(
            icone: Icons.manage_accounts_outlined,
            titre: 'Aucun compte',
            message:
                'Créez des comptes pour votre équipe ou pour les membres qui utilisent l’application.',
            libelleAction: 'Créer un compte',
            onAction: () => _ouvrirFormulaire(),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: provider.utilisateurs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 9),
      itemBuilder: (contexte, index) {
        final utilisateur = provider.utilisateurs[index];
        final estMoi = utilisateur.id == auth.utilisateur?.id;

        return AppCarte(
          padding: const EdgeInsets.all(14),
          onTap: () => _ouvrirFormulaire(utilisateur: utilisateur),
          child: Row(
            children: [
              AvatarMembre(
                nomComplet: utilisateur.nomComplet,
                taille: 46,
                bordure: utilisateur.actif
                    ? AppColors.primaire.withValues(alpha: 0.4)
                    : AppColors.texteDesactive.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            utilisateur.nomComplet,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        if (estMoi) ...[
                          const SizedBox(width: 6),
                          Text(
                            '(vous)',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.primaire,
                                ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      utilisateur.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        BadgeStatut(
                          libelle: utilisateur.role.libelle,
                          couleur: utilisateur.estAdmin
                              ? AppColors.primaire
                              : AppColors.info,
                          petit: true,
                        ),
                        const SizedBox(width: 6),
                        if (!utilisateur.actif)
                          BadgeStatut(
                            libelle: 'Désactivé',
                            couleur: AppColors.danger,
                            petit: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                onSelected: (action) {
                  if (action == 'modifier') _ouvrirFormulaire(utilisateur: utilisateur);
                  if (action == 'actif') _basculerActif(utilisateur);
                },
                itemBuilder: (contexte) => [
                  const PopupMenuItem(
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
                  if (!estMoi)
                    PopupMenuItem(
                      value: 'actif',
                      height: 44,
                      child: Row(
                        children: [
                          Icon(
                            utilisateur.actif
                                ? Icons.block_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 19,
                            color: utilisateur.actif
                                ? AppColors.danger
                                : AppColors.succes,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            utilisateur.actif ? 'Désactiver' : 'Réactiver',
                            style: TextStyle(
                              color: utilisateur.actif ? AppColors.danger : AppColors.succes,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
