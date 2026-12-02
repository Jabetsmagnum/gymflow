import '../utils/parse.dart';

enum RoleUtilisateur {
  admin('ADMIN', 'Administrateur'),
  receptionniste('RECEPTIONNISTE', 'Réceptionniste'),
  membre('MEMBRE', 'Membre');

  const RoleUtilisateur(this.code, this.libelle);

  final String code;
  final String libelle;

  static RoleUtilisateur depuisCode(String? code) {
    return values.firstWhere(
      (role) => role.code == code,
      orElse: () => RoleUtilisateur.membre,
    );
  }

  bool get estAdmin => this == RoleUtilisateur.admin;
  bool get estReceptionniste => this == RoleUtilisateur.receptionniste;
  bool get estStaff => this != RoleUtilisateur.membre;
}

class Utilisateur {
  const Utilisateur({
    required this.id,
    required this.nomComplet,
    required this.email,
    required this.role,
    required this.actif,
    this.creeLe,
  });

  final String id;
  final String nomComplet;
  final String email;
  final RoleUtilisateur role;
  final bool actif;
  final DateTime? creeLe;

  bool get estAdmin => role == RoleUtilisateur.admin;
  bool get estReceptionniste => role == RoleUtilisateur.receptionniste;
  bool get estStaff => role.estStaff;

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: lireString(json['id']) ?? '',
      nomComplet: lireString(json['nomComplet']) ?? 'Utilisateur',
      email: lireString(json['email']) ?? '',
      role: RoleUtilisateur.depuisCode(lireString(json['role'])),
      actif: json['actif'] != false,
      creeLe: lireDate(json['creeLe']),
    );
  }
}

class ReponseAuthentification {
  const ReponseAuthentification({
    required this.token,
    required this.utilisateur,
    this.membre,
  });

  final String token;
  final Utilisateur utilisateur;
  final dynamic membre;

  factory ReponseAuthentification.fromJson(Map<String, dynamic> json) {
    return ReponseAuthentification(
      token: lireString(json['token']) ?? '',
      utilisateur: Utilisateur.fromJson(
        Map<String, dynamic>.from(json['utilisateur'] as Map? ?? const {}),
      ),
      membre: json['membre'],
    );
  }
}
