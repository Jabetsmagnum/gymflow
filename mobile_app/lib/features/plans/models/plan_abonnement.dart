import '../../../core/utils/parse.dart';

class PlanAbonnement {
  const PlanAbonnement({
    required this.id,
    required this.nom,
    this.description,
    required this.dureeJours,
    required this.prix,
    required this.accesIllimite,
    this.nombreAbonnes = 0,
    this.creeLe,
  });

  final String id;
  final String nom;
  final String? description;
  final int dureeJours;
  final double prix;
  final bool accesIllimite;
  final int nombreAbonnes;
  final DateTime? creeLe;

  String get dureeLibelle {
    if (dureeJours >= 365) return '1 an';
    if (dureeJours % 30 == 0) {
      final mois = dureeJours ~/ 30;
      return mois == 1 ? '1 mois' : '$mois mois';
    }
    return '$dureeJours jours';
  }

  factory PlanAbonnement.fromJson(Map<String, dynamic> json) {
    return PlanAbonnement(
      id: lireString(json['id']) ?? '',
      nom: lireString(json['nom']) ?? 'Formule',
      description: lireString(json['description']),
      dureeJours: lireInt(json['dureeJours']),
      prix: lireDouble(json['prix']),
      accesIllimite: json['accesIllimite'] != false,
      nombreAbonnes: lireInt(json['nombreAbonnes']),
      creeLe: lireDate(json['creeLe']),
    );
  }
}
