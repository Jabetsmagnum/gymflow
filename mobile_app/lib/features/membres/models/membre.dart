import '../../../core/utils/parse.dart';

enum StatutMembre {
  actif('ACTIF', 'Actif'),
  expire('EXPIRE', 'Expiré'),
  suspendu('SUSPENDU', 'Suspendu');

  const StatutMembre(this.code, this.libelle);

  final String code;
  final String libelle;

  static StatutMembre depuisCode(String? code) {
    return values.firstWhere(
      (statut) => statut.code == code,
      orElse: () => StatutMembre.expire,
    );
  }
}

class PlanResume {
  const PlanResume({required this.id, required this.nom});

  final String id;
  final String nom;

  factory PlanResume.fromJson(Map<String, dynamic> json) {
    return PlanResume(
      id: lireString(json['id']) ?? '',
      nom: lireString(json['nom']) ?? 'Formule',
    );
  }
}

class AbonnementResume {
  const AbonnementResume({
    required this.id,
    required this.planId,
    required this.planNom,
    required this.dateDebut,
    required this.dateFin,
    required this.statut,
    required this.joursRestants,
    required this.dureeJours,
  });

  final String id;
  final String planId;
  final String planNom;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final String statut;
  final int joursRestants;
  final int dureeJours;

  bool get estActif => statut == 'EN_COURS' && joursRestants >= 0;

  double get progression {
    if (dureeJours <= 0) return 0;
    return (joursRestants / dureeJours).clamp(0.0, 1.0);
  }

  factory AbonnementResume.fromJson(Map<String, dynamic> json) {
    return AbonnementResume(
      id: lireString(json['id']) ?? '',
      planId: lireString(json['planId']) ?? '',
      planNom: lireString(json['planNom']) ?? 'Formule',
      dateDebut: lireDate(json['dateDebut']),
      dateFin: lireDate(json['dateFin']),
      statut: lireString(json['statut']) ?? 'EXPIRE',
      joursRestants: lireInt(json['joursRestants']),
      dureeJours: lireInt(json['dureeJours']),
    );
  }
}

class Membre {
  const Membre({
    required this.id,
    this.userId,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.telephone,
    this.email,
    this.photoUrl,
    required this.qrCodeToken,
    required this.statut,
    this.dateInscription,
    this.planActuel,
    this.abonnementActuel,
    this.creeLe,
  });

  final String id;
  final String? userId;
  final String matricule;
  final String nom;
  final String prenom;
  final String telephone;
  final String? email;
  final String? photoUrl;
  final String qrCodeToken;
  final StatutMembre statut;
  final DateTime? dateInscription;
  final PlanResume? planActuel;
  final AbonnementResume? abonnementActuel;
  final DateTime? creeLe;

  String get nomComplet => '$prenom $nom'.trim();
  bool get estActif => statut == StatutMembre.actif;
  bool get estSuspendu => statut == StatutMembre.suspendu;
  bool get abonnementValide => abonnementActuel?.estActif ?? false;
  int get joursRestants => abonnementActuel?.joursRestants ?? 0;

  factory Membre.fromJson(Map<String, dynamic> json) {
    final planJson = lireMap(json['planActuel']);
    final abonnementJson = lireMap(json['abonnementActuel']);

    return Membre(
      id: lireString(json['id']) ?? '',
      userId: lireString(json['userId']),
      matricule: lireString(json['matricule']) ?? '',
      nom: lireString(json['nom']) ?? '',
      prenom: lireString(json['prenom']) ?? '',
      telephone: lireString(json['telephone']) ?? '',
      email: lireString(json['email']),
      photoUrl: lireString(json['photoUrl']),
      qrCodeToken: lireString(json['qrCodeToken']) ?? '',
      statut: StatutMembre.depuisCode(lireString(json['statut'])),
      dateInscription: lireDate(json['dateInscription']),
      planActuel: planJson == null ? null : PlanResume.fromJson(planJson),
      abonnementActuel:
          abonnementJson == null ? null : AbonnementResume.fromJson(abonnementJson),
      creeLe: lireDate(json['creeLe']),
    );
  }
}
