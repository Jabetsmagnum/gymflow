import '../../../core/utils/parse.dart';
import '../../abonnements/models/abonnement.dart';
import '../../acces/models/log_acces.dart';
import '../../membres/models/membre.dart';

class StatistiquesMembre {
  const StatistiquesMembre({
    required this.totalPassages,
    required this.passagesMois,
  });

  final int totalPassages;
  final int passagesMois;

  factory StatistiquesMembre.fromJson(Map<String, dynamic> json) {
    return StatistiquesMembre(
      totalPassages: lireInt(json['totalPassages']),
      passagesMois: lireInt(json['passagesMois']),
    );
  }
}

class EspaceMembre {
  const EspaceMembre({
    required this.membre,
    required this.abonnements,
    required this.accesRecents,
    required this.statistiques,
  });

  final Membre membre;
  final List<Abonnement> abonnements;
  final List<LogAcces> accesRecents;
  final StatistiquesMembre statistiques;

  Abonnement? get abonnementEnCours {
    for (final abonnement in abonnements) {
      if (abonnement.enCours) return abonnement;
    }
    return abonnements.isEmpty ? null : abonnements.first;
  }

  factory EspaceMembre.fromJson(Map<String, dynamic> json) {
    return EspaceMembre(
      membre: Membre.fromJson(
        lireMap(json['membre']) ?? const <String, dynamic>{},
      ),
      abonnements: lireListeMap(json['abonnements'])
          .map(Abonnement.fromJson)
          .toList(),
      accesRecents: lireListeMap(json['accesRecents'])
          .map(LogAcces.fromJson)
          .toList(),
      statistiques: StatistiquesMembre.fromJson(
        lireMap(json['statistiques']) ?? const <String, dynamic>{},
      ),
    );
  }
}
