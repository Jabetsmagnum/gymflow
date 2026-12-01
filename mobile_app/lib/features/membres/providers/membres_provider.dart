import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';
import '../../abonnements/models/abonnement.dart';
import '../../acces/models/log_acces.dart';
import '../models/membre.dart';

/// Liste paginée, recherche, filtres et fiche détaillée des membres.
class MembresProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  final List<Membre> _membres = [];
  bool _chargement = false;
  bool _chargementPlus = false;
  bool _chargementDetail = false;
  String? _erreur;
  String? _erreurDetail;

  String _recherche = '';
  String? _statut;
  String? _planId;
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;

  Membre? _membreSelectionne;
  List<Abonnement> _abonnements = const [];
  List<LogAcces> _accesRecents = const [];

  List<Membre> get membres => List.unmodifiable(_membres);
  bool get chargement => _chargement;
  bool get chargementPlus => _chargementPlus;
  bool get chargementDetail => _chargementDetail;
  String? get erreur => _erreur;
  String? get erreurDetail => _erreurDetail;
  String get recherche => _recherche;
  String? get statut => _statut;
  String? get planId => _planId;
  int get total => _total;
  bool get aPageSuivante => _page < _totalPages;

  Membre? get membreSelectionne => _membreSelectionne;
  List<Abonnement> get abonnements => _abonnements;
  List<LogAcces> get accesRecents => _accesRecents;

  Future<void> charger({bool reinitialiser = true}) async {
    if (reinitialiser) {
      _page = 1;
      _totalPages = 1;
      _erreur = null;
    }
    if (_chargement || _chargementPlus) return;

    _chargement = true;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/membres',
        query: {
          if (_recherche.trim().isNotEmpty) 'search': _recherche.trim(),
          if (_statut != null) 'statut': _statut,
          if (_planId != null) 'plan_id': _planId,
          'page': _page,
          'limite': 20,
        },
      );
      final nouveaux = lireListeMap(reponse['donnees'])
          .map(Membre.fromJson)
          .toList();
      if (reinitialiser) {
        _membres
          ..clear()
          ..addAll(nouveaux);
      } else {
        _membres.addAll(nouveaux);
      }

      final pagination = lireMap(reponse['pagination']) ?? const <String, dynamic>{};
      _total = lireInt(pagination['total'] ?? _membres.length);
      _totalPages = lireInt(pagination['totalPages'] ?? 1);
      _erreur = null;
    } on ApiException catch (exception) {
      _erreur = exception.message;
    } catch (_) {
      _erreur = 'Impossible de charger la liste des membres.';
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> chargerPlus() async {
    if (!aPageSuivante || _chargement || _chargementPlus) return;
    _page += 1;
    _chargementPlus = true;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/membres',
        query: {
          if (_recherche.trim().isNotEmpty) 'search': _recherche.trim(),
          if (_statut != null) 'statut': _statut,
          if (_planId != null) 'plan_id': _planId,
          'page': _page,
          'limite': 20,
        },
      );
      _membres.addAll(
        lireListeMap(reponse['donnees']).map(Membre.fromJson),
      );
      final pagination = lireMap(reponse['pagination']) ?? const <String, dynamic>{};
      _totalPages = lireInt(pagination['totalPages'] ?? _page);
    } on ApiException catch (exception) {
      _erreur = exception.message;
      _page -= 1;
    } finally {
      _chargementPlus = false;
      notifyListeners();
    }
  }

  void definirRecherche(String valeur) {
    if (_recherche == valeur) return;
    _recherche = valeur;
  }

  Future<void> definirStatut(String? statut) async {
    if (_statut == statut) return;
    _statut = statut;
    await charger();
  }

  Future<void> definirPlan(String? planId) async {
    if (_planId == planId) return;
    _planId = planId;
    await charger();
  }

  Future<bool> chargerDetail(String id) async {
    _chargementDetail = true;
    _erreurDetail = null;
    _membreSelectionne = null;
    _abonnements = const [];
    _accesRecents = const [];
    notifyListeners();

    try {
      final reponse = await _api.get('/membres/$id');
      final donnees = lireMap(reponse['donnees']) ?? const <String, dynamic>{};
      _membreSelectionne = Membre.fromJson(
        lireMap(donnees['membre']) ?? const <String, dynamic>{},
      );
      _abonnements = lireListeMap(donnees['abonnements'])
          .map(Abonnement.fromJson)
          .toList();
      _accesRecents = lireListeMap(donnees['accesRecents'])
          .map(LogAcces.fromJson)
          .toList();
      return true;
    } on ApiException catch (exception) {
      _erreurDetail = exception.message;
      return false;
    } catch (_) {
      _erreurDetail = 'Impossible de charger la fiche du membre.';
      return false;
    } finally {
      _chargementDetail = false;
      notifyListeners();
    }
  }

  Future<Membre?> creer(Map<String, dynamic> donnees) async {
    try {
      final reponse = await _api.post('/membres', corps: donnees);
      final resultat = lireMap(reponse['donnees']) ?? const <String, dynamic>{};
      final membre = Membre.fromJson(
        lireMap(resultat['membre']) ?? const <String, dynamic>{},
      );
      await charger();
      return membre;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      notifyListeners();
      return null;
    } catch (_) {
      _erreur = 'Impossible de créer le membre.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> modifier(String id, Map<String, dynamic> donnees) async {
    try {
      await _api.put('/membres/$id', corps: donnees);
      await chargerDetail(id);
      await charger();
      return true;
    } on ApiException catch (exception) {
      _erreurDetail = exception.message;
      notifyListeners();
      return false;
    } catch (_) {
      _erreurDetail = 'Impossible de modifier le membre.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> changerStatut(String id, String statut) async {
    try {
      await _api.patch('/membres/$id/statut', corps: {'statut': statut});
      await chargerDetail(id);
      await charger();
      return true;
    } on ApiException catch (exception) {
      _erreurDetail = exception.message;
      notifyListeners();
      return false;
    } catch (_) {
      _erreurDetail = 'Impossible de modifier le statut du membre.';
      notifyListeners();
      return false;
    }
  }

  Future<String?> supprimer(String id) async {
    try {
      await _api.delete('/membres/$id');
      _membres.removeWhere((membre) => membre.id == id);
      _membreSelectionne = null;
      _total = _total > 0 ? _total - 1 : 0;
      notifyListeners();
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return 'Impossible de supprimer ce membre.';
    }
  }

  void reinitialiser() {
    _membres.clear();
    _membreSelectionne = null;
    _abonnements = const [];
    _accesRecents = const [];
    _recherche = '';
    _statut = null;
    _planId = null;
    _page = 1;
    _totalPages = 1;
    _total = 0;
    _erreur = null;
    _erreurDetail = null;
    notifyListeners();
  }

  void mettreAJourMembre(Membre membre) {
    final index = _membres.indexWhere((element) => element.id == membre.id);
    if (index >= 0) _membres[index] = membre;
    if (_membreSelectionne?.id == membre.id) _membreSelectionne = membre;
    notifyListeners();
  }
}
