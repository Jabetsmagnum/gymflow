/// Helpers de conversion tolérante des réponses JSON.
int lireInt(dynamic valeur) {
  if (valeur is num) return valeur.toInt();
  return int.tryParse(valeur?.toString() ?? '') ?? 0;
}

double lireDouble(dynamic valeur) {
  if (valeur is num) return valeur.toDouble();
  return double.tryParse(valeur?.toString() ?? '') ?? 0;
}

String? lireString(dynamic valeur) {
  if (valeur == null) return null;
  final texte = valeur.toString().trim();
  return texte.isEmpty ? null : texte;
}

DateTime? lireDate(dynamic valeur) {
  if (valeur is! String || valeur.isEmpty) return null;
  return DateTime.tryParse(valeur);
}

Map<String, dynamic>? lireMap(dynamic valeur) {
  if (valeur is Map) return Map<String, dynamic>.from(valeur);
  return null;
}

List<Map<String, dynamic>> lireListeMap(dynamic valeur) {
  if (valeur is! List) return const [];
  return valeur.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}
