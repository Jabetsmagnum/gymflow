import '../../../core/utils/parse.dart';

class AlerteExpiration {
  const AlerteExpiration({
    required this.membreId,
    required this.abonnementId,
    required this.matricule,
    required this.nomComplet,
    required this.telephone,
    this.photoUrl,
    required this.planNom,
    this.dateFin,
    required this.joursRestants,
    required this.statutMembre,
  });

  final String membreId;
  final String abonnementId;
  final String matricule;
  final String nomComplet;
  final String telephone;
  final String? photoUrl;
  final String planNom;
  final DateTime? dateFin;
  final int joursRestants;
  final String statutMembre;

  bool get estExpire => joursRestants < 0;

  factory AlerteExpiration.fromJson(Map<String, dynamic> json) {
    return AlerteExpiration(
      membreId: lireString(json['membreId']) ?? '',
      abonnementId: lireString(json['abonnementId']) ?? '',
      matricule: lireString(json['matricule']) ?? '',
      nomComplet: lireString(json['nomComplet']) ?? '',
      telephone: lireString(json['telephone']) ?? '',
      photoUrl: lireString(json['photoUrl']),
      planNom: lireString(json['planNom']) ?? 'Formule',
      dateFin: lireDate(json['dateFin']),
      joursRestants: lireInt(json['joursRestants']),
      statutMembre: lireString(json['statutMembre']) ?? 'EXPIRE',
    );
  }
}

class ReponseAlertes {
  const ReponseAlertes({
    required this.expirentBientot,
    required this.expires,
    required this.total,
    required this.jours,
  });

  final List<AlerteExpiration> expirentBientot;
  final List<AlerteExpiration> expires;
  final int total;
  final int jours;

  factory ReponseAlertes.fromJson(Map<String, dynamic> json) {
    final bientot = lireListeMap(json['expirentBientot']).map(AlerteExpiration.fromJson).toList();
    final expires = lireListeMap(json['expires']).map(AlerteExpiration.fromJson).toList();
    return ReponseAlertes(
      expirentBientot: bientot,
      expires: expires,
      total: lireInt(json['total'] ?? bientot.length + expires.length),
      jours: lireInt(json['jours'] ?? 7),
    );
  }
}
