import '../../../core/utils/parse.dart';

class Abonnement {
  const Abonnement({
    required this.id,
    required this.membreId,
    this.membreNomComplet,
    this.membreMatricule,
    this.membrePhotoUrl,
    required this.planId,
    required this.planNom,
    required this.dureeJours,
    required this.dateDebut,
    required this.dateFin,
    required this.montantPaye,
    required this.modePaiement,
    required this.statut,
    this.enregistreParNom,
    this.creeLe,
  });

  final String id;
  final String membreId;
  final String? membreNomComplet;
  final String? membreMatricule;
  final String? membrePhotoUrl;
  final String planId;
  final String planNom;
  final int dureeJours;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final double montantPaye;
  final String modePaiement;
  final String statut;
  final String? enregistreParNom;
  final DateTime? creeLe;

  bool get enCours => statut == 'EN_COURS';
  bool get annule => statut == 'ANNULE';

  int get joursRestants {
    if (dateFin == null) return 0;
    final maintenant = DateTime.now();
    final aujourdhui = DateTime(maintenant.year, maintenant.month, maintenant.day);
    final fin = DateTime(dateFin!.year, dateFin!.month, dateFin!.day);
    return fin.difference(aujourdhui).inDays;
  }

  factory Abonnement.fromJson(Map<String, dynamic> json) {
    return Abonnement(
      id: lireString(json['id']) ?? '',
      membreId: lireString(json['membreId']) ?? '',
      membreNomComplet: lireString(json['membreNomComplet']),
      membreMatricule: lireString(json['membreMatricule']),
      membrePhotoUrl: lireString(json['membrePhotoUrl']),
      planId: lireString(json['planId']) ?? '',
      planNom: lireString(json['planNom']) ?? 'Formule',
      dureeJours: lireInt(json['dureeJours']),
      dateDebut: lireDate(json['dateDebut']),
      dateFin: lireDate(json['dateFin']),
      montantPaye: lireDouble(json['montantPaye']),
      modePaiement: lireString(json['modePaiement']) ?? 'ESPECES',
      statut: lireString(json['statut']) ?? 'EXPIRE',
      enregistreParNom: lireString(json['enregistreParNom']),
      creeLe: lireDate(json['creeLe']),
    );
  }
}
