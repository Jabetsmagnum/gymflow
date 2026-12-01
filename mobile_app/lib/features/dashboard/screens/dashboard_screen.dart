import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_carte.dart';
import '../../../core/widgets/avatar_membre.dart';
import '../../../core/widgets/badges.dart';
import '../../../core/widgets/entetes.dart';
import '../../../core/widgets/etats.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/statistiques.dart';
import '../providers/dashboard_provider.dart';
import '../services/pdf_rapport.dart';

/// Tableau de bord du personnel : KPI, graphiques et export PDF.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onAllerAlertes});

  final VoidCallback? onAllerAlertes;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _exportEnCours = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DashboardProvider>();
      if (!provider.pret) provider.charger();
    });
  }

  Future<void> _rafraichir() async {
    await context.read<DashboardProvider>().charger(silencieux: true);
  }

  Future<void> _ouvrirExport() async {
    final auth = context.read<AuthProvider>();
    final choix = await showModalBottomSheet<String>(
      context: context,
      builder: (contexte) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Exporter en PDF',
                style: Theme.of(contexte).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Partagez les indicateurs de la salle avec votre équipe ou votre direction.',
                style: Theme.of(contexte).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.dashboard_outlined,
                  color: AppColors.primaire,
                ),
                title: const Text('Tableau de bord d’activité'),
                subtitle: const Text('KPI, revenus et derniers passages'),
                onTap: () => Navigator.of(contexte).pop('dashboard'),
              ),
              if (auth.estAdmin)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.description_outlined,
                    color: AppColors.primaire,
                  ),
                  title: const Text('Rapport global complet'),
                  subtitle: const Text(
                    'Annuaire des membres et synthèse financière',
                  ),
                  onTap: () => Navigator.of(contexte).pop('rapport'),
                ),
            ],
          ),
        ),
      ),
    );

    if (choix == null || !mounted) return;

    setState(() => _exportEnCours = true);
    try {
      if (choix == 'rapport') {
        final rapport = await context
            .read<DashboardProvider>()
            .chargerRapport();
        if (rapport == null) {
          if (mounted) {
            _afficherMessage(
              context.read<DashboardProvider>().erreur ??
                  'Impossible de générer le rapport.',
              erreur: true,
            );
          }
          return;
        }
        await partagerRapportGlobal(
          rapport: rapport,
          generePar: auth.utilisateur?.nomComplet ?? 'Administrateur',
        );
      } else {
        final statistiques = context.read<DashboardProvider>().statistiques;
        if (statistiques == null) return;
        await partagerTableauDeBord(
          statistiques: statistiques,
          generePar: auth.utilisateur?.nomComplet ?? 'Personnel',
        );
      }
    } catch (_) {
      if (mounted) {
        _afficherMessage(
          'L’export PDF a échoué. Vérifiez l’espace de stockage de votre appareil.',
          erreur: true,
        );
      }
    } finally {
      if (mounted) setState(() => _exportEnCours = false);
    }
  }

  void _afficherMessage(String message, {bool erreur = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: erreur ? AppColors.danger : AppColors.surfaceHaute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final auth = context.watch<AuthProvider>();
    final statistiques = dashboard.statistiques;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _rafraichir,
          color: AppColors.primaire,
          backgroundColor: AppColors.surface,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              _entete(context, auth),
              const SizedBox(height: 22),
              if (dashboard.chargement && statistiques == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Chargement(message: 'Chargement des indicateurs…'),
                )
              else if (dashboard.erreur != null && statistiques == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: BandeauErreur(
                    message: dashboard.erreur!,
                    onReessayer: () => dashboard.charger(),
                  ),
                )
              else if (statistiques != null) ...[
                _grilleKpi(context, statistiques),
                if (statistiques.kpis.alertesExpiration > 0) ...[
                  const SizedBox(height: 16),
                  _bandeauAlertes(context, statistiques.kpis),
                ],
                const SizedBox(height: 24),
                _carteRevenus(context, statistiques),
                const SizedBox(height: 20),
                _carteRepartition(context, statistiques),
                const SizedBox(height: 20),
                _carteTopPlans(context, statistiques),
                const SizedBox(height: 20),
                _carteDernieresEntrees(context, statistiques),
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: _exportEnCours ? null : _ouvrirExport,
                    icon: _exportEnCours
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: Text(
                      _exportEnCours
                          ? 'Génération du PDF…'
                          : 'Exporter le tableau de bord',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _entete(BuildContext context, AuthProvider auth) {
    final maintenant = DateTime.now();
    final date = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(maintenant);
    final dateFormatee = date.isEmpty
        ? date
        : '${date[0].toUpperCase()}${date.substring(1)}';
    final prenom = auth.utilisateur?.nomComplet.split(' ').first ?? '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TABLEAU DE BORD',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaire,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Bonjour $prenom',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                dateFormatee,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.texteSecondaire),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.degradePrincipal,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  initiales(auth.utilisateur?.nomComplet ?? 'GY'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.fond,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              auth.utilisateur?.role.libelle ?? '',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.texteSecondaire),
            ),
          ],
        ),
      ],
    );
  }

  Widget _grilleKpi(BuildContext context, Statistiques statistiques) {
    final kpis = statistiques.kpis;
    final variation = kpis.variationRevenus;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.42,
      children: [
        CarteKpi(
          libelle: 'Revenus du mois',
          valeur: formatMontant(kpis.revenusMois),
          icone: Icons.payments_outlined,
          couleur: AppColors.primaire,
          detail:
              '${variation >= 0 ? '+' : ''}${variation.toStringAsFixed(0)} % vs mois dernier',
        ),
        CarteKpi(
          libelle: 'Membres actifs',
          valeur: formatNombre(kpis.membresActifs),
          icone: Icons.groups_2_outlined,
          couleur: AppColors.succes,
          detail: '${kpis.membresTotal} membres au total',
        ),
        CarteKpi(
          libelle: 'Entrées aujourd’hui',
          valeur: formatNombre(kpis.entreesJour),
          icone: Icons.login_rounded,
          couleur: AppColors.info,
          detail: 'Passages autorisés',
        ),
        CarteKpi(
          libelle: 'Alertes à 7 jours',
          valeur: formatNombre(kpis.alertesExpiration),
          icone: Icons.notification_important_outlined,
          couleur: AppColors.avertissement,
          detail: kpis.alertesExpiration > 0 ? 'À relancer' : 'Tout est à jour',
          onTap: widget.onAllerAlertes,
        ),
      ],
    );
  }

  Widget _bandeauAlertes(BuildContext context, KpisDashboard kpis) {
    return AppCarte(
      onTap: widget.onAllerAlertes,
      couleur: AppColors.avertissement.withValues(alpha: 0.08),
      bordure: AppColors.avertissement.withValues(alpha: 0.35),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.avertissement.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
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
                  '${pluriel(kpis.alertesExpiration, 'abonnement expire', 'abonnements expirent')} dans les 7 jours',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Contactez les membres concernés pour renouveler.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.avertissement,
          ),
        ],
      ),
    );
  }

  Widget _carteRevenus(BuildContext context, Statistiques statistiques) {
    final evolution = statistiques.evolutionRevenus;
    final maximum = evolution.fold<double>(
      0,
      (valeur, element) => element.revenus > valeur ? element.revenus : valeur,
    );
    final maxY = maximum <= 0 ? 1000.0 : maximum * 1.25;
    final intervalle = maxY / 4;

    return AppCarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnteteSection(
            titre: 'Revenus sur 6 mois',
            sousTitre: 'Encaissements des abonnements',
            action: 'Détail',
            onAction: _ouvrirExport,
          ),
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.surfaceHaute,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final libelle = evolution[group.x].libelle;
                      return BarTooltipItem(
                        '$libelle\n${formatMontant(rod.toY)}',
                        const TextStyle(
                          color: AppColors.texte,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: intervalle <= 0 ? 1000 : intervalle,
                      getTitlesWidget: (valeur, meta) => SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 6,
                        child: Text(
                          formatMontantCompact(valeur),
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.texteDesactive,
                          ),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (valeur, meta) {
                        final index = valeur.toInt();
                        if (index < 0 || index >= evolution.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 8,
                          child: Text(
                            moisCourt(evolution[index].mois),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.texteSecondaire,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: intervalle <= 0 ? 1000 : intervalle,
                  getDrawingHorizontalLine: (valeur) => FlLine(
                    color: AppColors.bordure.withValues(alpha: 0.6),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(evolution.length, (index) {
                  final element = evolution[index];
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: element.revenus,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            AppColors.primaireSombre,
                            AppColors.primaireClair,
                          ],
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: AppColors.surfaceHaute.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  );
                }),
              ),
              duration: const Duration(milliseconds: 450),
            ),
          ),
        ],
      ),
    );
  }

  Widget _carteRepartition(BuildContext context, Statistiques statistiques) {
    final repartition = statistiques.repartitionStatuts;
    final total = repartition.fold<int>(
      0,
      (somme, element) => somme + element.total,
    );

    Color couleur(String statut) => switch (statut) {
      'ACTIF' => AppColors.succes,
      'SUSPENDU' => AppColors.danger,
      _ => AppColors.avertissement,
    };

    return AppCarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EnteteSection(
            titre: 'Répartition des membres',
            sousTitre: 'État des abonnements',
          ),
          Row(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 40,
                        startDegreeOffset: -90,
                        sections: repartition
                            .map(
                              (element) => PieChartSectionData(
                                value: element.total.toDouble(),
                                color: couleur(element.statut),
                                radius: 18,
                                showTitle: false,
                              ),
                            )
                            .toList(),
                      ),
                      duration: const Duration(milliseconds: 400),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatNombre(total),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'membres',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: repartition.map((element) {
                    final pourcentage = total == 0
                        ? 0
                        : (element.total / total * 100).round();
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: couleur(element.statut),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              libelleStatutMembre(element.statut),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.texte),
                            ),
                          ),
                          Text(
                            '${element.total}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          SizedBox(
                            width: 40,
                            child: Text(
                              '$pourcentage %',
                              textAlign: TextAlign.right,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _carteTopPlans(BuildContext context, Statistiques statistiques) {
    if (statistiques.topPlans.isEmpty) return const SizedBox.shrink();
    final maximum = statistiques.topPlans.fold<int>(
      1,
      (valeur, plan) => plan.total > valeur ? plan.total : valeur,
    );

    return AppCarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EnteteSection(
            titre: 'Formules les plus souscrites',
            sousTitre: 'Performance commerciale',
          ),
          ...List.generate(statistiques.topPlans.length, (index) {
            final plan = statistiques.topPlans[index];
            return Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: index == 0
                              ? AppColors.primaire.withValues(alpha: 0.16)
                              : AppColors.surfaceHaute,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: index == 0
                                ? AppColors.primaire
                                : AppColors.texteSecondaire,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          plan.nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        formatMontant(plan.revenus),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.texte,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: plan.total / maximum,
                            minHeight: 6,
                            backgroundColor: AppColors.surfaceHaute,
                            color: index == 0
                                ? AppColors.primaire
                                : AppColors.primaireSombre,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        pluriel(plan.total, 'souscription'),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _carteDernieresEntrees(
    BuildContext context,
    Statistiques statistiques,
  ) {
    return AppCarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EnteteSection(
            titre: 'Derniers passages',
            sousTitre: 'Contrôle d’accès en temps réel',
          ),
          if (statistiques.dernieresEntrees.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Aucun passage enregistré pour le moment.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            ...statistiques.dernieresEntrees.map(
              (passage) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    AvatarMembre(
                      nomComplet: passage.nomAffiche,
                      photoUrl: passage.photoUrl,
                      taille: 38,
                      bordure: passage.autorise
                          ? AppColors.succes.withValues(alpha: 0.4)
                          : AppColors.danger.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            passage.nomAffiche,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            passage.membreMatricule ??
                                passage.identifiantTente ??
                                '—',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        BadgeStatut(
                          libelle: passage.autorise ? 'Autorisé' : 'Refusé',
                          couleur: passage.autorise
                              ? AppColors.succes
                              : AppColors.danger,
                          petit: true,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formatHeure(
                            passage.dateHeurePassage?.toIso8601String(),
                          ),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
