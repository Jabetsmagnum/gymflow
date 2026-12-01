import '../utils/parse.dart';

/// Enveloppe générique des listes paginées renvoyées par l'API.
class ResultatPagine<T> {
  const ResultatPagine({
    required this.donnees,
    required this.page,
    required this.limite,
    required this.total,
    required this.totalPages,
  });

  final List<T> donnees;
  final int page;
  final int limite;
  final int total;
  final int totalPages;

  bool get aPageSuivante => page < totalPages;

  factory ResultatPagine.depuisJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parser,
  ) {
    final liste = lireListeMap(json['donnees']).map(parser).toList();
    final pagination = lireMap(json['pagination']) ?? const <String, dynamic>{};

    return ResultatPagine<T>(
      donnees: liste,
      page: lireInt(pagination['page'] ?? 1),
      limite: lireInt(pagination['limite'] ?? liste.length),
      total: lireInt(pagination['total'] ?? liste.length),
      totalPages: lireInt(pagination['totalPages'] ?? 1),
    );
  }
}
