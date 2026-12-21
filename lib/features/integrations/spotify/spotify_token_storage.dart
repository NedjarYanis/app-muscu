import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure Keychain/Keystore storage for Spotify PKCE Client ID and OAuth tokens.
///
/// Guarantees ZERO client secret or token ever enters Git or SharedPreferences.
class SpotifyTokenStorage {
  SpotifyTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  static const String _clientIdKey = 'spotify_pkce_client_id';
  static const String _accessTokenKey = 'spotify_pkce_access_token';
  static const String _refreshTokenKey = 'spotify_pkce_refresh_token';
  static const String _expiresAtMsKey = 'spotify_pkce_expires_at_ms';
  static const String _pendingVerifierKey = 'spotify_pkce_pending_verifier';
  static const String _pendingStateKey = 'spotify_pkce_pending_state';

  final FlutterSecureStorage _storage;

  Future<String?> readClientId() => _safeRead(_clientIdKey);

  Future<void> saveClientId(String clientId) async {
    final trimmed = clientId.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _clientIdKey);
      return;
    }
    await _storage.write(key: _clientIdKey, value: trimmed);
  }

  Future<void> savePendingPkce({
    required String codeVerifier,
    required String state,
  }) async {
    await _storage.write(key: _pendingVerifierKey, value: codeVerifier);
    await _storage.write(key: _pendingStateKey, value: state);
  }

  Future<({String verifier, String state})?> readPendingPkce() async {
    final verifier = await _safeRead(_pendingVerifierKey);
    final state = await _safeRead(_pendingStateKey);
    if (verifier == null || state == null) return null;
    return (verifier: verifier, state: state);
  }

  Future<void> clearPendingPkce() async {
    await _storage.delete(key: _pendingVerifierKey);
    await _storage.delete(key: _pendingStateKey);
  }

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    required int expiresInSeconds,
  }) async {
    final expiresAtMs =
        DateTime.now().toUtc().millisecondsSinceEpoch +
        (expiresInSeconds * 1000);
    await _storage.write(key: _accessTokenKey, value: accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
    await _storage.write(key: _expiresAtMsKey, value: expiresAtMs.toString());
  }

  Future<({String accessToken, String? refreshToken, DateTime? expiresAtUtc})?>
  readTokens() async {
    final accessToken = await _safeRead(_accessTokenKey);
    if (accessToken == null) return null;
    final refreshToken = await _safeRead(_refreshTokenKey);
    final rawExpiry = await _safeRead(_expiresAtMsKey);
    final expiryMs = rawExpiry != null ? int.tryParse(rawExpiry) : null;
    return (
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAtUtc: expiryMs != null
          ? DateTime.fromMillisecondsSinceEpoch(expiryMs, isUtc: true)
          : null,
    );
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _expiresAtMsKey);
    await clearPendingPkce();
  }

  Future<String?> _safeRead(String key) async {
    try {
      final value = await _storage.read(key: key);
      if (value == null || value.trim().isEmpty) return null;
      return value.trim();
    } catch (_) {
      return null;
    }
  }
}

final spotifyTokenStorageProvider = Provider<SpotifyTokenStorage>((ref) {
  return SpotifyTokenStorage();
});
