import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Client HTTP unique de l'application.
///
/// - injecte automatiquement le jeton JWT ;
/// - applique un timeout de 60 s (cold start Render) ;
/// - déclenche la déconnexion automatique sur une réponse 401.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final TokenStorage _stockage = TokenStorage();
  late final Dio _dio;
  bool _initialise = false;

  /// Callback branché sur AuthProvider pour purger la session expirée.
  void Function()? onUnauthorized;

  void initialiser() {
    if (_initialise) return;

    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.timeout,
        receiveTimeout: ApiConfig.timeout,
        sendTimeout: ApiConfig.timeout,
        responseType: ResponseType.json,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _stockage.lireToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (erreur, handler) {
          final statut = erreur.response?.statusCode;
          final chemin = erreur.requestOptions.path;
          final estAuthentification =
              chemin.contains('/auth/login') || chemin.contains('/auth/initialisation');

          if (statut == 401 && !estAuthentification) {
            onUnauthorized?.call();
          }
          handler.next(erreur);
        },
      ),
    );

    _initialise = true;
  }

  Future<Map<String, dynamic>> get(
    String chemin, {
    Map<String, dynamic>? query,
  }) =>
      _executer(() => _dio.get(chemin, queryParameters: query));

  Future<Map<String, dynamic>> post(
    String chemin, {
    Object? corps,
    Map<String, dynamic>? query,
  }) =>
      _executer(() => _dio.post(chemin, data: corps, queryParameters: query));

  Future<Map<String, dynamic>> put(String chemin, {Object? corps}) =>
      _executer(() => _dio.put(chemin, data: corps));

  Future<Map<String, dynamic>> patch(String chemin, {Object? corps}) =>
      _executer(() => _dio.patch(chemin, data: corps));

  Future<Map<String, dynamic>> delete(String chemin, {Object? corps}) =>
      _executer(() => _dio.delete(chemin, data: corps));

  Future<Map<String, dynamic>> _executer(
    Future<Response<dynamic>> Function() action,
  ) async {
    try {
      final reponse = await action();
      final donnees = reponse.data;

      if (donnees is Map<String, dynamic>) return donnees;
      if (donnees is Map) return Map<String, dynamic>.from(donnees);

      throw const ApiException('Le serveur a renvoyé une réponse inattendue.');
    } on DioException catch (erreur) {
      throw ApiException.depuisDio(erreur);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Une erreur inattendue est survenue.');
    }
  }
}
