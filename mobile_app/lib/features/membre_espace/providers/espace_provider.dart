import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';
import '../../acces/models/log_acces.dart';
import '../models/espace_membre.dart';

/// Espace personnel du membre connecté (badge, abonnement, passages).
class EspaceProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  EspaceMembre? _espace;
  bool _chargement = false;
  String? _erreur;
  int? _statutErreur;

  List<LogAcces>? _passages;
  bool _chargementPassages = false;
  String? _erreurPassages;

  EspaceMembre? get espace => _espace;
  bool get chargement => _chargement;
  String? get erreur => _erreur;

  /// Code HTTP de la dernière erreur, pour distinguer l'absence de fiche (404).
  int? get statutErreur => _statutErreur;
  bool get ficheIntrouvable => _statutErreur == 404;

  List<LogAcces> get passages => _passages ?? _espace?.accesRecents ?? const [];
  bool get chargementPassages => _chargementPassages;
  String? get erreurPassages => _erreurPassages;

  Future<void> charger({bool silencieux = false}) async {
    if (_chargement) return;
    _chargement = true;
    if (!silencieux) _erreur = null;
    notifyListeners();

    try {
      final reponse = await _api.get('/membres/moi/espace');
      _espace = EspaceMembre.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      _erreur = null;
      _statutErreur = null;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      _statutErreur = exception.statut;
    } catch (_) {
      _erreur = 'Impossible de charger votre espace membre.';
      _statutErreur = null;
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  /// Charge l'historique détaillé des passages du membre (60 derniers).
  Future<void> chargerPassages({bool silencieux = false}) async {
    if (_chargementPassages) return;
    _chargementPassages = true;
    if (!silencieux) _erreurPassages = null;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/membres/moi/acces',
        query: const {'limite': 60},
      );
      final donnees = lireMap(reponse['donnees']);
      _passages = lireListeMap(donnees?['passages'])
          .map(LogAcces.fromJson)
          .toList();
      _erreurPassages = null;
    } on ApiException catch (exception) {
      _erreurPassages = exception.message;
    } catch (_) {
      _erreurPassages = 'Impossible de charger votre historique de passages.';
    } finally {
      _chargementPassages = false;
      notifyListeners();
    }
  }

  void reinitialiser() {
    _espace = null;
    _erreur = null;
    _statutErreur = null;
    _chargement = false;
    _passages = null;
    _chargementPassages = false;
    _erreurPassages = null;
    notifyListeners();
  }
}
