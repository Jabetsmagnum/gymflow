import '../../../core/utils/parse.dart';
import '../../acces/models/log_acces.dart';
import '../../membres/models/membre.dart';
import '../../plans/models/plan_abonnement.dart';

class KpisDashboard {
  const KpisDashboard({
    required this.revenusTotal,
    required this.revenusMois,
    required this.revenusMoisPrecedent,
    required this.membresTotal,
    required this.membresActifs,
    required this.membresExpires,
    required this.membresSuspendus,
    required this.entreesJour,
    required this.alertesExpiration,
  });

  final double revenusTotal;
  final double revenusMois;
  final double revenusMoisPrecedent;
  final int membresTotal;
  final int membresActifs;
  final int membresExpires;
  final int membresSuspendus;
  final int entreesJour;
  final int alertesExpiration;

  double get variationRevenus {
    if (revenusMoisPrecedent <= 0) return revenusMois > 0 ? 100 : 0;
    return ((revenusMois - revenusMoisPrecedent) / revenusMoisPrecedent) * 100;
  }

  factory KpisDashboard.fromJson(Map<String, dynamic> json) {
    return KpisDashboard(
      revenusTotal: lireDouble(json['revenusTotal']),
      revenusMois: lireDouble(json['revenusMois']),
      revenusMoisPrecedent: lireDouble(json['revenusMoisPrecedent']),
      membresTotal: lireInt(json['membresTotal']),
      membresActifs: lireInt(json['membresActifs']),
      membresExpires: lireInt(json['membresExpires']),
      membresSuspendus: lireInt(json['membresSuspendus']),
      entreesJour: lireInt(json['entreesJour']),
      alertesExpiration: lireInt(json['alertesExpiration']),
    );
  }
}

class RepartitionStatut {
  const RepartitionStatut({required this.statut, required this.total});

  final String statut;
  final int total;

  factory RepartitionStatut.fromJson(Map<String, dynamic> json) {
    return RepartitionStatut(
      statut: lireString(json['statut']) ?? 'EXPIRE',
      total: lireInt(json['total']),
    );
  }
}

class EvolutionRevenu {
  const EvolutionRevenu({
    required this.mois,
    required this.libelle,
    required this.revenus,
  });

  final String mois;
  final String libelle;
  final double revenus;

  factory EvolutionRevenu.fromJson(Map<String, dynamic> json) {
    return EvolutionRevenu(
      mois: lireString(json['mois']) ?? '',
      libelle: lireString(json['libelle']) ?? '',
      revenus: lireDouble(json['revenus']),
    );
  }
}

class TopPlan {
  const TopPlan({required this.nom, required this.total, required this.revenus});

  final String nom;
  final int total;
  final double revenus;

  factory TopPlan.fromJson(Map<String, dynamic> json) {
    return TopPlan(
      nom: lireString(json['nom']) ?? 'Formule',
      total: lireInt(json['total']),
      revenus: lireDouble(json['revenus']),
    );
  }
}

class Statistiques {
  const Statistiques({
    required this.kpis,
    required this.repartitionStatuts,
    required this.evolutionRevenus,
    required this.topPlans,
    required this.dernieresEntrees,
  });

  final KpisDashboard kpis;
  final List<RepartitionStatut> repartitionStatuts;
  final List<EvolutionRevenu> evolutionRevenus;
  final List<TopPlan> topPlans;
  final List<LogAcces> dernieresEntrees;

  factory Statistiques.fromJson(Map<String, dynamic> json) {
    return Statistiques(
      kpis: KpisDashboard.fromJson(
        lireMap(json['kpis']) ?? const <String, dynamic>{},
      ),
      repartitionStatuts: lireListeMap(json['repartitionStatuts'])
          .map(RepartitionStatut.fromJson)
          .toList(),
      evolutionRevenus: lireListeMap(json['evolutionRevenus'])
          .map(EvolutionRevenu.fromJson)
          .toList(),
      topPlans: lireListeMap(json['topPlans']).map(TopPlan.fromJson).toList(),
      dernieresEntrees: lireListeMap(json['dernieresEntrees'])
          .map(LogAcces.fromJson)
          .toList(),
    );
  }
}

class RapportGlobal {
  const RapportGlobal({
    required this.genereLe,
    required this.statistiques,
    required this.membres,
    required this.plans,
  });

  final DateTime? genereLe;
  final Statistiques statistiques;
  final List<Membre> membres;
  final List<PlanAbonnement> plans;

  factory RapportGlobal.fromJson(Map<String, dynamic> json) {
    return RapportGlobal(
      genereLe: lireDate(json['genereLe']),
      statistiques: Statistiques.fromJson(
        lireMap(json['statistiques']) ?? const <String, dynamic>{},
      ),
      membres: lireListeMap(json['membres']).map(Membre.fromJson).toList(),
      plans: lireListeMap(json['plans']).map(PlanAbonnement.fromJson).toList(),
    );
  }
}
