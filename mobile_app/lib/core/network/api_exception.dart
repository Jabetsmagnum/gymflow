import 'package:dio/dio.dart';

/// Exception métier unifiée pour toutes les erreurs de l'API.
class ApiException implements Exception {
  const ApiException(this.message, {this.statut, this.details = const []});

  final String message;
  final int? statut;
  final List<String> details;

  bool get estNonAutorise => statut == 401;

  factory ApiException.depuisDio(DioException erreur) {
    switch (erreur.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          'Le serveur met trop de temps à répondre. Il est peut-être en cours de réveil '
          '(Render) ; réessayez dans quelques instants.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Impossible de joindre le serveur. Vérifiez votre connexion internet '
          "et l'adresse de l'API.",
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          'La connexion sécurisée avec le serveur a échoué. Vérifiez le certificat SSL.',
        );
      case DioExceptionType.cancel:
        return const ApiException('La requête a été annulée.');
      case DioExceptionType.badResponse:
        final donnees = erreur.response?.data;
        var message = 'Une erreur est survenue (code ${erreur.response?.statusCode}).';
        final details = <String>[];

        if (donnees is Map) {
          if (donnees['message'] is String) {
            message = donnees['message'] as String;
          }
          final erreurs = donnees['erreurs'];
          if (erreurs is List) {
            for (final element in erreurs) {
              if (element is Map) {
                final champ = element['champ']?.toString() ?? '';
                final texte = element['message']?.toString() ?? '';
                if (texte.isNotEmpty) {
                  details.add(champ.isEmpty ? texte : '$champ : $texte');
                }
              }
            }
          }
        }

        return ApiException(
          details.isEmpty ? message : '$message\n${details.join('\n')}',
          statut: erreur.response?.statusCode,
          details: details,
        );
      case DioExceptionType.unknown:
        final message = erreur.message?.toLowerCase() ?? '';
        if (message.contains('socket') || message.contains('network')) {
          return const ApiException(
            'Connexion au serveur impossible. Vérifiez que le serveur est démarré '
            'et que votre appareil est connecté au même réseau.',
          );
        }
        return const ApiException('Une erreur réseau inattendue est survenue.');
    }
  }

  @override
  String toString() => message;
}
