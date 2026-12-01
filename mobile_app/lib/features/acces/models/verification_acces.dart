import '../../../core/utils/parse.dart';
import '../../membres/models/membre.dart';

class VerificationAcces {
  const VerificationAcces({
    required this.autorise,
    this.membre,
    required this.joursRestants,
    this.motif,
    this.dateHeure,
    this.logId,
  });

  final bool autorise;
  final Membre? membre;
  final int joursRestants;
  final String? motif;
  final DateTime? dateHeure;
  final String? logId;

  factory VerificationAcces.fromJson(Map<String, dynamic> json) {
    final membreJson = lireMap(json['membre']);
    return VerificationAcces(
      autorise: json['autorise'] == true,
      membre: membreJson == null ? null : Membre.fromJson(membreJson),
      joursRestants: lireInt(json['joursRestants']),
      motif: lireString(json['motif']),
      dateHeure: lireDate(json['dateHeure']),
      logId: lireString(json['logId']),
    );
  }
}
