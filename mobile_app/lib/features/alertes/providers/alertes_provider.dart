import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/parse.dart';
import '../models/alerte.dart';

/// Alertes d'expiration et compteur de navigation.
class AlertesProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  ReponseAlertes? _alertes;
  bool _chargement = false;
  String? _erreur;
  int _jours = 7;

  ReponseAlertes? get alertes => _alertes;
  bool get chargement => _chargement;
  String? get erreur => _erreur;
  int get jours => _jours;
  int get total => _alertes?.total ?? 0;
  int get nombreBientot => _alertes?.expirentBientot.length ?? 0;
  int get nombreExpires => _alertes?.expires.length ?? 0;

  Future<void> charger({bool silencieux = false, int? jours}) async {
    if (jours != null) _jours = jours;
    if (_chargement) return;
    _chargement = true;
    if (!silencieux) _erreur = null;
    notifyListeners();

    try {
      final reponse = await _api.get(
        '/alertes/expirations',
        query: {'jours': _jours},
      );
      _alertes = ReponseAlertes.fromJson(
        lireMap(reponse['donnees']) ?? const <String, dynamic>{},
      );
      _erreur = null;
    } on ApiException catch (exception) {
      _erreur = exception.message;
    } catch (_) {
      _erreur = 'Impossible de charger les alertes d’expiration.';
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> changerHorizon(int jours) async {
    if (_jours == jours) return;
    _jours = jours;
    await charger();
  }

  void reinitialiser() {
    _alertes = null;
    _erreur = null;
    _chargement = false;
    _jours = 7;
    notifyListeners();
  }
}
