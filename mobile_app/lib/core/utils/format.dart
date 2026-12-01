import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';

final NumberFormat _formatMontant = NumberFormat.currency(
  locale: 'fr_FR',
  symbol: r'$',
  decimalDigits: 2,
);
final NumberFormat _formatNombre = NumberFormat.decimalPattern('fr_FR');
final DateFormat _formatDate = DateFormat('dd/MM/yyyy');
final DateFormat _formatDateHeure = DateFormat('dd/MM/yyyy à HH:mm');
final DateFormat _formatHeure = DateFormat('HH:mm');

const List<String> _moisCourts = [
  'Jan',
  'Fév',
  'Mar',
  'Avr',
  'Mai',
  'Juin',
  'Juil',
  'Août',
  'Sep',
  'Oct',
  'Nov',
  'Déc',
];

String formatMontant(num? montant) => _formatMontant.format(montant ?? 0);

/// Convertit une saisie utilisateur (« 12,50 » ou « 12.50 ») en montant.
double? lireMontantSaisie(String? texte) {
  final valeur = (texte ?? '')
      .trim()
      .replaceAll(' ', '')
      .replaceAll('\u202f', '')
      .replaceAll(',', '.');
  return double.tryParse(valeur);
}

/// Prépare un montant pour un champ de saisie, sans séparateur de milliers.
String montantPourSaisie(num? montant) {
  final valeur = (montant ?? 0).toDouble();
  final texte = valeur.toStringAsFixed(2);
  if (texte.endsWith('.00')) return texte.substring(0, texte.length - 3);
  if (texte.endsWith('0')) return texte.substring(0, texte.length - 1);
  return texte;
}

String formatMontantCompact(num? montant) {
  final valeur = (montant ?? 0).toDouble();
  if (valeur >= 1000000) return '${_formatNombre.format(valeur / 1000000)} M';
  if (valeur >= 1000) return '${_formatNombre.format(valeur / 1000)} k';
  return _formatNombre.format(valeur);
}

String formatNombre(num? nombre) => _formatNombre.format(nombre ?? 0);

String formatDate(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  final date = DateTime.tryParse(iso);
  return date == null ? '—' : _formatDate.format(date);
}

String formatDateHeure(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  final date = DateTime.tryParse(iso)?.toLocal();
  return date == null ? '—' : _formatDateHeure.format(date);
}

String formatHeure(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  final date = DateTime.tryParse(iso)?.toLocal();
  return date == null ? '—' : _formatHeure.format(date);
}

String formatDateObjet(DateTime? date) =>
    date == null ? '—' : _formatDate.format(date);

String moisCourt(String mois) {
  final parties = mois.split('-');
  if (parties.length < 2) return mois;
  final index = int.tryParse(parties[1]);
  if (index == null || index < 1 || index > 12) return mois;
  return _moisCourts[index - 1];
}

String initiales(String nomComplet) {
  final mots = nomComplet
      .trim()
      .split(RegExp(r'\s+'))
      .where((mot) => mot.isNotEmpty)
      .toList();
  if (mots.isEmpty) return '?';
  if (mots.length == 1) {
    final mot = mots.first;
    return mot.length >= 2
        ? mot.substring(0, 2).toUpperCase()
        : mot.toUpperCase();
  }
  return '${mots.first[0]}${mots.last[0]}'.toUpperCase();
}

String texteJoursRestants(int? jours) {
  if (jours == null) return 'Aucun abonnement';
  if (jours < 0) return 'Expiré depuis ${-jours} j';
  if (jours == 0) return "Expire aujourd'hui";
  if (jours == 1) return '1 jour restant';
  return '$jours jours restants';
}

Color couleurJoursRestants(int? jours) {
  if (jours == null) return AppColors.texteSecondaire;
  if (jours < 0) return AppColors.danger;
  if (jours <= 7) return AppColors.avertissement;
  return AppColors.succes;
}

String libelleModePaiement(String? mode) => switch (mode) {
  'ESPECES' => 'Espèces',
  'MOBILE_MONEY' => 'Mobile Money',
  'CARTE' => 'Carte bancaire',
  _ => mode ?? '—',
};

String libelleStatutAbonnement(String? statut) => switch (statut) {
  'EN_COURS' => 'En cours',
  'EXPIRE' => 'Expiré',
  'ANNULE' => 'Annulé',
  _ => statut ?? '—',
};

String libelleStatutMembre(String? statut) => switch (statut) {
  'ACTIF' => 'Actif',
  'EXPIRE' => 'Expiré',
  'SUSPENDU' => 'Suspendu',
  _ => statut ?? '—',
};

String libelleRole(String? role) => switch (role) {
  'ADMIN' => 'Administrateur',
  'RECEPTIONNISTE' => 'Réceptionniste',
  'MEMBRE' => 'Membre',
  _ => role ?? '—',
};

String pluriel(int nombre, String singulier, [String? plurielMot]) {
  final mot = nombre > 1 ? (plurielMot ?? '${singulier}s') : singulier;
  return '$nombre $mot';
}

/// Normalise les caractères hors Latin-1 pour les polices intégrées PDF (Helvetica).
String textePdf(String texte) {
  return texte
      .replaceAll('\u202f', ' ')
      .replaceAll('\u00a0', ' ')
      .replaceAll('\u2019', "'")
      .replaceAll('\u2018', "'")
      .replaceAll('\u2014', '-')
      .replaceAll('\u2013', '-')
      .replaceAll('\u2022', '-')
      .replaceAll('\u2026', '...')
      .replaceAll('\u0153', 'oe')
      .replaceAll('\u0152', 'OE');
}
