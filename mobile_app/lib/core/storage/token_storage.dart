import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage sécurisé du jeton JWT (Keystore Android).
class TokenStorage {
  static const String _cleToken = 'gymflow_token_jwt';

  final FlutterSecureStorage _stockage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<String?> lireToken() async {
    try {
      return await _stockage.read(key: _cleToken);
    } catch (_) {
      return null;
    }
  }

  Future<void> enregistrerToken(String token) async {
    await _stockage.write(key: _cleToken, value: token);
  }

  Future<void> supprimerToken() async {
    try {
      await _stockage.delete(key: _cleToken);
    } catch (_) {
      // La purge est best-effort : on ne bloque jamais la déconnexion.
    }
  }
}
