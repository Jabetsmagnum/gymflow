import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/etats.dart';
import '../models/log_acces.dart';
import '../providers/acces_provider.dart';

/// Journal complet des passages avec filtre par résultat.
class HistoriqueAccesScreen extends StatefulWidget {
  const HistoriqueAccesScreen({super.key});

  @override
  State<HistoriqueAccesScreen> createState() => _HistoriqueAccesScreenState();
}

class _HistoriqueAccesScreenState extends State<HistoriqueAccesScreen> {
  final _defilement = ScrollController();

  @override
  void initState() {
    super.initState();
    _defilement.addListener(_surDefilement);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AccesProvider>().chargerHistorique();
    });
  }

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  void _surDefilement() {
    if (!_defilement.hasClients) return;
    if (_defilement.position.pixels >=
        _defilement.position.maxScrollExtent - 240) {
      context.read<AccesProvider>().chargerPlusHistorique();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AccesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Historique des accès')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatNombre(provider.total)} passages enregistrés',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    'Journal de sécurité',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primaire,
                        ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 58,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                children: [
                  _filtre(context, provider, null, 'Tous'),
                  const SizedBox(width: 8),
                  _filtre(context, provider, 'AUTORISE', 'Autorisés'),
                  const SizedBox(width: 8),
                  _filtre(context, provider, 'REFUSE', 'Refusés'),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.chargerHistorique(),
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

  Widget _filtre(
    BuildContext context,
    AccesProvider provider,
    String? valeur,
    String libelle,
  ) {
    return ChoiceChip(
      label: Text(libelle),
      selected: provider.filtreStatut == valeur,
      onSelected: (_) => provider.definirFiltre(valeur),
    );
  }

  Widget _contenu(BuildContext context, AccesProvider provider) {
    if (provider.chargementHistorique && provider.historique.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Chargement(message: 'Chargement du journal…'),
        ],
      );
    }

    if (provider.erreurHistorique != null && provider.historique.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 80),
          BandeauErreur(
            message: provider.erreurHistorique!,
            onReessayer: () => provider.chargerHistorique(),
          ),
        ],
      );
    }

    if (provider.historique.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 30),
          EtatVide(
            icone: Icons.history_rounded,
            titre: 'Aucun passage',
            message:
                'Les contrôles d’accès effectués au scanner apparaîtront ici, avec leur résultat.',
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _defilement,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: provider.historique.length + (provider.aPageSuivante ? 1 : 0),
      itemBuilder: (contexte, index) {
        if (index >= provider.historique.length) {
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

        final passage = provider.historique[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _TuilePassage(passage: passage),
        );
      },
    );
  }
}

class _TuilePassage extends StatelessWidget {
  const _TuilePassage({required this.passage});

  final LogAcces passage;

  @override
  Widget build(BuildContext context) {
    final autorise = passage.autorise;

    return AppCarte(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          AvatarMembre(
            nomComplet: passage.nomAffiche,
            photoUrl: passage.photoUrl,
            taille: 42,
            bordure: (autorise ? AppColors.succes : AppColors.danger)
                .withValues(alpha: 0.4),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        passage.nomAffiche,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    BadgeStatut(
                      libelle: autorise ? 'Autorisé' : 'Refusé',
                      couleur: autorise ? AppColors.succes : AppColors.danger,
                      petit: true,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  passage.membreMatricule ??
                      passage.identifiantTente ??
                      'Identifiant inconnu',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                if (passage.motifRefus != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    passage.motifRefus!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.danger,
                        ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatHeure(passage.dateHeurePassage?.toIso8601String()),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                formatDate(passage.dateHeurePassage?.toIso8601String()),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (passage.verifieParNom != null) ...[
                const SizedBox(height: 3),
                Text(
                  passage.verifieParNom!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.texteDesactive,
                      ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
