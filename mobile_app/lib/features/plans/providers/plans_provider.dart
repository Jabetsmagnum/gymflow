import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';
import '../models/plan_abonnement.dart';

/// Formules d'abonnement : lecture pour tout le personnel, écriture ADMIN.
class PlansProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  List<PlanAbonnement> _plans = const [];
  bool _chargement = false;
  String? _erreur;

  List<PlanAbonnement> get plans => _plans;
  bool get chargement => _chargement;
  String? get erreur => _erreur;
  bool get vide => !_chargement && _plans.isEmpty;

  Future<void> charger({bool silencieux = false}) async {
    if (_chargement) return;
    _chargement = true;
    if (!silencieux) _erreur = null;
    notifyListeners();

    try {
      final reponse = await _api.get('/plans');
      _plans = lireListeMap(reponse['donnees']).map(PlanAbonnement.fromJson).toList();
      _erreur = null;
    } on ApiException catch (exception) {
      _erreur = exception.message;
    } catch (_) {
      _erreur = 'Impossible de charger les formules d’abonnement.';
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  Future<PlanAbonnement?> creer(Map<String, dynamic> donnees) async {
    try {
      final reponse = await _api.post('/plans', corps: donnees);
      final plan = PlanAbonnement.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      await charger(silencieux: true);
      return plan;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      notifyListeners();
      return null;
    } catch (_) {
      _erreur = 'Impossible de créer la formule.';
      notifyListeners();
      return null;
    }
  }

  Future<PlanAbonnement?> modifier(String id, Map<String, dynamic> donnees) async {
    try {
      final reponse = await _api.put('/plans/$id', corps: donnees);
      final plan = PlanAbonnement.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      await charger(silencieux: true);
      return plan;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      notifyListeners();
      return null;
    } catch (_) {
      _erreur = 'Impossible de modifier la formule.';
      notifyListeners();
      return null;
    }
  }

  Future<String?> supprimer(String id) async {
    try {
      await _api.delete('/plans/$id');
      _plans = _plans.where((plan) => plan.id != id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return 'Impossible de supprimer cette formule.';
    }
  }

  void effacerErreur() {
    _erreur = null;
    notifyListeners();
  }
}
