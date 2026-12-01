import 'package:flutter/foundation.dart';

import '../../../core/models/utilisateur.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';

/// Gestion des comptes du personnel et des membres (ADMIN).
class UtilisateursProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  final List<Utilisateur> _utilisateurs = [];
  bool _chargement = false;
  String? _erreur;
  String? _filtreRole;
  String _recherche = '';

  List<Utilisateur> get utilisateurs => List.unmodifiable(_utilisateurs);
  bool get chargement => _chargement;
  String? get erreur => _erreur;
  String? get filtreRole => _filtreRole;

  Future<void> charger({bool silencieux = false}) async {
    if (_chargement) return;
    _chargement = true;
    if (!silencieux) _erreur = null;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/utilisateurs',
        query: {
          if (_recherche.trim().isNotEmpty) 'search': _recherche.trim(),
          if (_filtreRole != null) 'role': _filtreRole,
          'limite': 100,
        },
      );
      _utilisateurs
        ..clear()
        ..addAll(lireListeMap(reponse['donnees']).map(Utilisateur.fromJson));
      _erreur = null;
    } on ApiException catch (exception) {
      _erreur = exception.message;
    } catch (_) {
      _erreur = 'Impossible de charger les comptes utilisateurs.';
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> definirRecherche(String valeur) async {
    _recherche = valeur;
    await charger();
  }

  Future<void> definirRole(String? role) async {
    if (_filtreRole == role) return;
    _filtreRole = role;
    await charger();
  }

  Future<Utilisateur?> creer(Map<String, dynamic> donnees) async {
    try {
      final reponse = await _api.post('/utilisateurs', corps: donnees);
      final utilisateur = Utilisateur.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      await charger(silencieux: true);
      return utilisateur;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      notifyListeners();
      return null;
    } catch (_) {
      _erreur = 'Impossible de créer le compte.';
      notifyListeners();
      return null;
    }
  }

  Future<Utilisateur?> modifier(String id, Map<String, dynamic> donnees) async {
    try {
      final reponse = await _api.put('/utilisateurs/$id', corps: donnees);
      final utilisateur = Utilisateur.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      await charger(silencieux: true);
      return utilisateur;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      notifyListeners();
      return null;
    } catch (_) {
      _erreur = 'Impossible de modifier le compte.';
      notifyListeners();
      return null;
    }
  }

  Future<String?> supprimer(String id) async {
    try {
      await _api.delete('/utilisateurs/$id');
      await charger(silencieux: true);
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return 'Impossible de désactiver ce compte.';
    }
  }

  void reinitialiser() {
    _utilisateurs.clear();
    _erreur = null;
    _chargement = false;
    _filtreRole = null;
    _recherche = '';
    notifyListeners();
  }
}
