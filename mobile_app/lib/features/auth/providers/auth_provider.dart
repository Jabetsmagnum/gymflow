import 'package:flutter/foundation.dart';

import '../../../core/models/utilisateur.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/utils/parse.dart';
import '../../membres/models/membre.dart';

enum EtatAuth { initialisation, deconnecte, connecte }

/// Source de vérité de la session : jeton JWT, compte et fiche membre liée.
class AuthProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;
  final TokenStorage _stockage = TokenStorage();

  EtatAuth _etat = EtatAuth.initialisation;
  Utilisateur? _utilisateur;
  Membre? _membre;
  bool _enCours = false;
  bool _configurationRequise = false;
  String? _erreur;
  String? _messageSession;

  EtatAuth get etat => _etat;
  Utilisateur? get utilisateur => _utilisateur;
  Membre? get membre => _membre;
  bool get enCours => _enCours;
  bool get configurationRequise => _configurationRequise;
  String? get erreur => _erreur;
  String? get messageSession => _messageSession;
  bool get estAdmin => _utilisateur?.estAdmin ?? false;
  bool get estReceptionniste => _utilisateur?.estReceptionniste ?? false;
  bool get estStaff => _utilisateur?.estStaff ?? false;

  Future<void> initialiser() async {
    final token = await _stockage.lireToken();

    if (token == null || token.isEmpty) {
      await _verifierConfiguration();
      _etat = EtatAuth.deconnecte;
      notifyListeners();
      return;
    }

    try {
      final reponse = await _api.get('/auth/me');
      final donnees = lireMap(reponse['donnees']) ?? const <String, dynamic>{};
      _utilisateur = Utilisateur.fromJson(
        lireMap(donnees['utilisateur']) ?? const <String, dynamic>{},
      );
      final membreJson = lireMap(donnees['membre']);
      _membre = membreJson == null ? null : Membre.fromJson(membreJson);
      _etat = EtatAuth.connecte;
      _configurationRequise = false;
      _erreur = null;
    } on ApiException catch (exception) {
      // Jeton expiré ou serveur indisponible : on repart proprement sur l'écran
      // de connexion. Le message explique le cas d'un serveur endormi (Render).
      await _stockage.supprimerToken();
      _etat = EtatAuth.deconnecte;
      _configurationRequise = false;
      _utilisateur = null;
      _membre = null;
      _erreur = exception.statut == 401
          ? 'Votre session a expiré. Veuillez vous reconnecter.'
          : exception.message;
    } catch (_) {
      await _stockage.supprimerToken();
      _etat = EtatAuth.deconnecte;
      _configurationRequise = false;
    }

    notifyListeners();
  }

  /// Interroge l'API pour savoir si le premier compte ADMIN doit être créé.
  Future<void> _verifierConfiguration() async {
    try {
      final reponse = await _api.get('/auth/initialisation');
      final donnees = lireMap(reponse['donnees']) ?? const <String, dynamic>{};
      _configurationRequise = donnees['requise'] == true;
      if (!_configurationRequise) _erreur = null;
    } on ApiException catch (exception) {
      _configurationRequise = false;
      _erreur = exception.message;
    } catch (_) {
      _configurationRequise = false;
    }
  }

  Future<bool> connexion({required String email, required String motDePasse}) async {
    _enCours = true;
    _erreur = null;
    _messageSession = null;
    notifyListeners();

    try {
      final reponse = await _api.post(
        '/auth/login',
        corps: {'email': email.trim(), 'motDePasse': motDePasse},
      );
      final donnees = lireMap(reponse['donnees']) ?? const <String, dynamic>{};
      await _appliquerSession(donnees);
      _configurationRequise = false;
      return true;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      return false;
    } catch (_) {
      _erreur = 'Connexion impossible. Vérifiez votre connexion internet.';
      return false;
    } finally {
      _enCours = false;
      notifyListeners();
    }
  }

  /// Crée le premier administrateur puis ouvre directement sa session.
  Future<bool> creerAdministrateur({
    required String nomComplet,
    required String email,
    required String motDePasse,
  }) async {
    _enCours = true;
    _erreur = null;
    _messageSession = null;
    notifyListeners();

    try {
      final reponse = await _api.post(
        '/auth/initialisation',
        corps: {
          'nomComplet': nomComplet.trim(),
          'email': email.trim(),
          'motDePasse': motDePasse,
        },
      );
      final donnees = lireMap(reponse['donnees']) ?? const <String, dynamic>{};
      await _appliquerSession(donnees);
      _configurationRequise = false;
      return true;
    } on ApiException catch (exception) {
      _erreur = exception.message;
      return false;
    } catch (_) {
      _erreur = 'Création du compte impossible. Vérifiez votre connexion internet.';
      return false;
    } finally {
      _enCours = false;
      notifyListeners();
    }
  }

  Future<void> _appliquerSession(Map<String, dynamic> donnees) async {
    final token = lireString(donnees['token']);
    if (token == null) {
      throw const ApiException('Le serveur n’a pas renvoyé de jeton de connexion.');
    }

    await _stockage.enregistrerToken(token);
    _utilisateur = Utilisateur.fromJson(
      lireMap(donnees['utilisateur']) ?? const <String, dynamic>{},
    );
    final membreJson = lireMap(donnees['membre']);
    _membre = membreJson == null ? null : Membre.fromJson(membreJson);
    _etat = EtatAuth.connecte;
    _erreur = null;
  }

  Future<void> deconnexion() async {
    await _stockage.supprimerToken();
    _utilisateur = null;
    _membre = null;
    _erreur = null;
    _messageSession = null;
    _configurationRequise = false;
    _etat = EtatAuth.deconnecte;
    notifyListeners();
  }

  /// Appelé par l'intercepteur réseau lorsqu'une réponse 401 est reçue.
  Future<void> deconnexionAutomatique() async {
    if (_etat != EtatAuth.connecte) return;
    await _stockage.supprimerToken();
    _utilisateur = null;
    _membre = null;
    _configurationRequise = false;
    _etat = EtatAuth.deconnecte;
    _messageSession = null;
    _erreur = 'Votre session a expiré. Veuillez vous reconnecter.';
    notifyListeners();
  }

  /// Rafraîchit la fiche membre après une souscription ou une modification.
  void mettreAJourMembre(Membre? membre) {
    _membre = membre;
    notifyListeners();
  }

  void effacerMessageSession() {
    _messageSession = null;
    notifyListeners();
  }

  void effacerErreur() {
    _erreur = null;
    notifyListeners();
  }
}
