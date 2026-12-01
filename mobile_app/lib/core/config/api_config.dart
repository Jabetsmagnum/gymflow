/// Configuration réseau centralisée de l'application.
///
/// Par défaut, l'émulateur Android contacte le serveur local via 10.0.2.2.
/// Pour un appareil physique ou un déploiement Render, lancez l'application avec :
///   flutter run --dart-define=API_BASE_URL=https://mon-api.onrender.com/api/v1
///   flutter build apk --release --dart-define=API_BASE_URL=https://mon-api.onrender.com/api/v1
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api/v1',
  );

  /// Délai généreux pour absorber le cold start de Render (jusqu'à 60 s).
  static const Duration timeout = Duration(seconds: 60);

  static const String nomApplication = 'GymFlow';
  static const String devise = 'FCFA';
}
