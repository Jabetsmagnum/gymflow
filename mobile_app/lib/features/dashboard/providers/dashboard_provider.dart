import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';
import '../models/statistiques.dart';

/// Chargement des statistiques du tableau de bord et du rapport global.
class DashboardProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  Statistiques? _statistiques;
  bool _chargement = false;
  String? _erreur;

  Statistiques? get statistiques => _statistiques;
  bool get chargement => _chargement;
  String? get erreur => _erreur;
  bool get pret => _statistiques != null;

  Future<void> charger({bool silencieux = false}) async {
    if (_chargement) return;
    _chargement = true;
    if (!silencieux) _erreur = null;
    notifyListeners();

    try {
      final reponse = await _api.get('/dashboard/stats');
      _statistiques = Statistiques.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      _erreur = null;
    } on ApiException catch (exception) {
      _erreur = exception.message;
    } catch (_) {
      _erreur = 'Impossible de charger le tableau de bord.';
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  /// Réinitialise l'état à la déconnexion.
  void reinitialiser() {
    _statistiques = null;
    _erreur = null;
    _chargement = false;
    notifyListeners();
  }

  /// Récupère le rapport complet réservé à l'administrateur (export PDF).
  Future<RapportGlobal?> chargerRapport() async {
    try {
      final reponse = await _api.get('/dashboard/rapport');
      return RapportGlobal.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
    } on ApiException catch (exception) {
      _erreur = exception.message;
      notifyListeners();
      return null;
    } catch (_) {
      _erreur = 'Impossible de générer le rapport global.';
      notifyListeners();
      return null;
    }
  }
}
