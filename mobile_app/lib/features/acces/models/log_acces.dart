import '../../../core/utils/parse.dart';

class LogAcces {
  const LogAcces({
    required this.id,
    this.membreId,
    this.membreNomComplet,
    this.membreMatricule,
    this.photoUrl,
    this.identifiantTente,
    this.dateHeurePassage,
    required this.statutAcces,
    this.motifRefus,
    this.verifieParNom,
  });

  final String id;
  final String? membreId;
  final String? membreNomComplet;
  final String? membreMatricule;
  final String? photoUrl;
  final String? identifiantTente;
  final DateTime? dateHeurePassage;
  final String statutAcces;
  final String? motifRefus;
  final String? verifieParNom;

  bool get autorise => statutAcces == 'AUTORISE';
  String get nomAffiche => membreNomComplet ?? 'Badge inconnu';

  factory LogAcces.fromJson(Map<String, dynamic> json) {
    return LogAcces(
      id: lireString(json['id']) ?? '',
      membreId: lireString(json['membreId']),
      membreNomComplet: lireString(json['membreNomComplet']),
      membreMatricule: lireString(json['membreMatricule']),
      photoUrl: lireString(json['photoUrl']),
      identifiantTente: lireString(json['identifiantTente']),
      dateHeurePassage: lireDate(json['dateHeurePassage']),
      statutAcces: lireString(json['statutAcces']) ?? 'REFUSE',
      motifRefus: lireString(json['motifRefus']),
      verifieParNom: lireString(json['verifieParNom']),
    );
  }
}
