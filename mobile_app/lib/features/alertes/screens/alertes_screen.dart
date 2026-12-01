import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/etats.dart';
import '../../membres/screens/membre_detail_screen.dart';
import '../models/alerte.dart';
import '../providers/alertes_provider.dart';

/// Alertes d'expiration : abonnements à relancer et abonnements expirés.
class AlertesScreen extends StatefulWidget {
  const AlertesScreen({super.key});

  @override
  State<AlertesScreen> createState() => _AlertesScreenState();
}

class _AlertesScreenState extends State<AlertesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AlertesProvider>();
      if (provider.alertes == null) provider.charger();
    });
  }

  Future<void> _ouvrirMembre(String membreId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MembreDetailScreen(membreId: membreId)),
    );
    if (!mounted) return;
    await context.read<AlertesProvider>().charger(silencieux: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlertesProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Alertes d’expiration'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Bientôt (${provider.nombreBientot})'),
              Tab(text: 'Expirés (${provider.nombreExpires})'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Relancez les membres avant la fin de leur abonnement.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    PopupMenuButton<int>(
                      tooltip: 'Horizon',
                      initialValue: provider.jours,
                      onSelected: provider.changerHorizon,
                      itemBuilder: (contexte) => const [
                        PopupMenuItem(value: 7, child: Text('7 jours')),
                        PopupMenuItem(value: 15, child: Text('15 jours')),
                        PopupMenuItem(value: 30, child: Text('30 jours')),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHaute,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.bordure),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.tune_rounded,
                              size: 15,
                              color: AppColors.texteSecondaire,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${provider.jours} j',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _corps(context, provider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _corps(BuildContext context, AlertesProvider provider) {
    if (provider.chargement && provider.alertes == null) {
      return const Chargement(message: 'Chargement des alertes…');
    }

    if (provider.erreur != null && provider.alertes == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 40),
            BandeauErreur(
              message: provider.erreur!,
              onReessayer: () => provider.charger(),
            ),
          ],
        ),
      );
    }

    final alertes = provider.alertes;

    return TabBarView(
      children: [
        _ListeAlertes(
          alertes: alertes?.expirentBientot ?? const [],
          vide: 'Aucun abonnement n’expire dans les ${provider.jours} prochains jours.',
          onRafraichir: () => provider.charger(silencieux: true),
          onOuvrir: _ouvrirMembre,
          expire: false,
        ),
        _ListeAlertes(
          alertes: alertes?.expires ?? const [],
          vide: 'Aucun abonnement expiré sur les 30 derniers jours.',
          onRafraichir: () => provider.charger(silencieux: true),
          onOuvrir: _ouvrirMembre,
          expire: true,
        ),
      ],
    );
  }
}

class _ListeAlertes extends StatelessWidget {
  const _ListeAlertes({
    required this.alertes,
    required this.vide,
    required this.onRafraichir,
    required this.onOuvrir,
    required this.expire,
  });

  final List<AlerteExpiration> alertes;
  final String vide;
  final Future<void> Function() onRafraichir;
  final void Function(String membreId) onOuvrir;
  final bool expire;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRafraichir,
      color: AppColors.primaire,
      backgroundColor: AppColors.surface,
      child: alertes.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 30),
                EtatVide(
                  icone: expire
                      ? Icons.event_available_outlined
                      : Icons.notifications_none_rounded,
                  titre: 'Aucune alerte',
                  message: vide,
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              itemCount: alertes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (contexte, index) {
                final alerte = alertes[index];
                return _CarteAlerte(
                  alerte: alerte,
                  onTap: () => onOuvrir(alerte.membreId),
                );
              },
            ),
    );
  }
}

class _CarteAlerte extends StatelessWidget {
  const _CarteAlerte({required this.alerte, required this.onTap});

  final AlerteExpiration alerte;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final jours = alerte.joursRestants;
    final couleur = couleurJoursRestants(jours);

    return AppCarte(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      bordure: couleur.withValues(alpha: 0.28),
      child: Column(
        children: [
          Row(
            children: [
              AvatarMembre(
                nomComplet: alerte.nomComplet,
                photoUrl: alerte.photoUrl,
                taille: 46,
                bordure: couleur.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alerte.nomComplet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${alerte.matricule}  •  ${alerte.planNom}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: couleur.withValues(alpha: 0.35)),
                ),
                child: Column(
                  children: [
                    Text(
                      jours < 0 ? '${-jours}' : '$jours',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: couleur,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      jours < 0 ? 'j. de retard' : 'jours',
                      style: TextStyle(fontSize: 8.5, color: couleur),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.fond.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  jours < 0 ? Icons.event_busy_outlined : Icons.event_outlined,
                  size: 15,
                  color: AppColors.texteSecondaire,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    jours < 0
                        ? 'Expiré le ${formatDate(alerte.dateFin?.toIso8601String())}'
                        : 'Expire le ${formatDate(alerte.dateFin?.toIso8601String())}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.texte,
                        ),
                  ),
                ),
                const Icon(
                  Icons.phone_outlined,
                  size: 14,
                  color: AppColors.texteSecondaire,
                ),
                const SizedBox(width: 5),
                Text(
                  alerte.telephone,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: AppColors.texteDesactive,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
