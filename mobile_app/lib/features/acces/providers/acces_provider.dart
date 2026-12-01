import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';
import '../models/log_acces.dart';
import '../models/verification_acces.dart';

/// Vérification des badges et historique des passages.
class AccesProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  VerificationAcces? _derniereVerification;
  bool _verificationEnCours = false;
  String? _erreurVerification;

  final List<LogAcces> _historique = [];
  bool _chargementHistorique = false;
  bool _chargementPlus = false;
  String? _erreurHistorique;
  String? _filtreStatut;
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;

  VerificationAcces? get derniereVerification => _derniereVerification;
  bool get verificationEnCours => _verificationEnCours;
  String? get erreurVerification => _erreurVerification;

  List<LogAcces> get historique => List.unmodifiable(_historique);
  bool get chargementHistorique => _chargementHistorique;
  bool get chargementPlus => _chargementPlus;
  String? get erreurHistorique => _erreurHistorique;
  String? get filtreStatut => _filtreStatut;
  int get total => _total;
  bool get aPageSuivante => _page < _totalPages;

  Future<VerificationAcces?> verifier({
    String? qrCodeToken,
    String? matricule,
  }) async {
    if (_verificationEnCours) return null;
    _verificationEnCours = true;
    _erreurVerification = null;
    notifyListeners();

    try {
      final reponse = await _api.post(
        '/acces/verifier',
        corps: {
          if (qrCodeToken != null && qrCodeToken.isNotEmpty)
            'qr_code_token': qrCodeToken,
          if (matricule != null && matricule.isNotEmpty) 'matricule': matricule,
        },
      );
      _derniereVerification = VerificationAcces.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      return _derniereVerification;
    } on ApiException catch (exception) {
      _erreurVerification = exception.message;
      return null;
    } catch (_) {
      _erreurVerification = 'La vérification du badge a échoué.';
      return null;
    } finally {
      _verificationEnCours = false;
      notifyListeners();
    }
  }

  Future<void> chargerHistorique({bool reinitialiser = true}) async {
    if (reinitialiser) {
      _page = 1;
      _totalPages = 1;
      _erreurHistorique = null;
    }
    if (_chargementHistorique || _chargementPlus) return;

    _chargementHistorique = true;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/acces/historique',
        query: {
          if (_filtreStatut != null) 'statut': _filtreStatut,
          'page': _page,
          'limite': 25,
        },
      );
      final passages = lireListeMap(reponse['donnees'])
          .map(LogAcces.fromJson)
          .toList();
      if (reinitialiser) {
        _historique
          ..clear()
          ..addAll(passages);
      } else {
        _historique.addAll(passages);
      }
      final pagination = lireMap(reponse['pagination']) ?? const <String, dynamic>{};
      _total = lireInt(pagination['total'] ?? _historique.length);
      _totalPages = lireInt(pagination['totalPages'] ?? 1);
      _erreurHistorique = null;
    } on ApiException catch (exception) {
      _erreurHistorique = exception.message;
    } catch (_) {
      _erreurHistorique = 'Impossible de charger l’historique des passages.';
    } finally {
      _chargementHistorique = false;
      notifyListeners();
    }
  }

  Future<void> chargerPlusHistorique() async {
    if (!aPageSuivante || _chargementHistorique || _chargementPlus) return;
    _page += 1;
    _chargementPlus = true;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/acces/historique',
        query: {
          if (_filtreStatut != null) 'statut': _filtreStatut,
          'page': _page,
          'limite': 25,
        },
      );
      _historique.addAll(
        lireListeMap(reponse['donnees']).map(LogAcces.fromJson),
      );
      final pagination = lireMap(reponse['pagination']) ?? const <String, dynamic>{};
      _totalPages = lireInt(pagination['totalPages'] ?? _page);
    } on ApiException catch (exception) {
      _erreurHistorique = exception.message;
      _page -= 1;
    } finally {
      _chargementPlus = false;
      notifyListeners();
    }
  }

  Future<void> definirFiltre(String? statut) async {
    if (_filtreStatut == statut) return;
    _filtreStatut = statut;
    await chargerHistorique();
  }

  void reinitialiserVerification() {
    _derniereVerification = null;
    _erreurVerification = null;
    notifyListeners();
  }
}
