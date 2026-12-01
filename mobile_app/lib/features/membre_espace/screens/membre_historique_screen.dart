import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/etats.dart';
import '../../acces/models/log_acces.dart';
import '../providers/espace_provider.dart';

/// Historique personnel des passages au contrôle d'accès.
class MembreHistoriqueScreen extends StatefulWidget {
  const MembreHistoriqueScreen({super.key, required this.onRafraichir});

  final Future<void> Function() onRafraichir;

  @override
  State<MembreHistoriqueScreen> createState() => _MembreHistoriqueScreenState();
}

class _MembreHistoriqueScreenState extends State<MembreHistoriqueScreen> {
  String? _filtre;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<EspaceProvider>();
      if (provider.passages.isEmpty && !provider.chargementPassages) {
        provider.chargerPassages();
      }
    });
  }

  Future<void> _rafraichir() async {
    final provider = context.read<EspaceProvider>();
    await Future.wait([
      widget.onRafraichir(),
      provider.chargerPassages(silencieux: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EspaceProvider>();
    final tous = provider.passages;
    final passages = switch (_filtre) {
      'AUTORISE' => tous.where((passage) => passage.autorise).toList(),
      'REFUSE' => tous.where((passage) => !passage.autorise).toList(),
      _ => tous,
    };
    final autorises = tous.where((passage) => passage.autorise).length;
    final refuses = tous.length - autorises;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MON ACTIVITÉ',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primaire,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Historique',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatNombre(autorises)} passages validés • ${formatNombre(refuses)} refusés',
                    style: Theme.of(context).textTheme.bodySmall,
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
                  _puce('Tous', null, tous.length),
                  const SizedBox(width: 8),
                  _puce('Validés', 'AUTORISE', autorises),
                  const SizedBox(width: 8),
                  _puce('Refusés', 'REFUSE', refuses),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _rafraichir,
                color: AppColors.primaire,
                backgroundColor: AppColors.surface,
                child: _contenu(context, provider, passages),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _puce(String libelle, String? valeur, int nombre) {
    return ChoiceChip(
      label: Text('$libelle ($nombre)'),
      selected: _filtre == valeur,
      onSelected: (_) => setState(() => _filtre = valeur),
    );
  }

  Widget _contenu(
    BuildContext context,
    EspaceProvider provider,
    List<LogAcces> passages,
  ) {
    if (provider.chargementPassages && provider.passages.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 100),
          Chargement(message: 'Chargement de votre historique…'),
        ],
      );
    }

    if (provider.erreurPassages != null && provider.passages.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 60),
          BandeauErreur(
            message: provider.erreurPassages!,
            onReessayer: () => provider.chargerPassages(),
          ),
        ],
      );
    }

    if (passages.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 24),
          EtatVide(
            icone: Icons.history_toggle_off_rounded,
            titre: _filtre == null ? 'Aucun passage' : 'Aucun résultat',
            message: _filtre == null
                ? 'Vos passages à la salle apparaîtront ici dès votre première visite.'
                : 'Aucun passage ne correspond à ce filtre.',
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      itemCount: passages.length,
      itemBuilder: (contexte, index) {
        final passage = passages[index];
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
    final couleur = passage.autorise ? AppColors.succes : AppColors.danger;

    return AppCarte(
      padding: const EdgeInsets.all(13),
      bordure: couleur.withValues(alpha: 0.22),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              passage.autorise ? Icons.login_rounded : Icons.block_rounded,
              size: 20,
              color: couleur,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  passage.autorise ? 'Entrée autorisée' : 'Entrée refusée',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  passage.motifRefus ?? 'Contrôle effectué à l’accueil',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                if (passage.verifieParNom != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Vérifié par ${passage.verifieParNom}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.texteDesactive,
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
              BadgeStatut(
                libelle: passage.autorise ? 'Validé' : 'Refusé',
                couleur: couleur,
                petit: true,
              ),
              const SizedBox(height: 5),
              Text(
                formatDate(passage.dateHeurePassage?.toIso8601String()),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                formatHeure(passage.dateHeurePassage?.toIso8601String()),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.texteDesactive,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
