import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Pure Dart OAuth 2.0 PKCE helpers for Spotify Web API.
///
/// Strict 0 € / SideStore compliance:
/// - ZERO `client_secret` anywhere in code, requests, or Git.
/// - Cryptographically secure random verifier (`Random.secure()`).
/// - S256 challenge via `package:crypto`.
abstract final class SpotifyPkce {
  static const String authorizeEndpoint =
      'https://accounts.spotify.com/authorize';
  static const String tokenEndpoint = 'https://accounts.spotify.com/api/token';
  static const String defaultRedirectUri = 'appmuscu://spotify-callback';

  static const List<String> defaultScopes = [
    'user-read-playback-state',
    'user-modify-playback-state',
    'user-read-currently-playing',
  ];

  static const String _unreservedChars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

  /// Generates a high-entropy PKCE `code_verifier` (length 43..128, default 64).
  static String generateCodeVerifier({int length = 64, Random? random}) {
    final safeLength = length.clamp(43, 128).toInt();
    final rng = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < safeLength; i++) {
      buffer.write(_unreservedChars[rng.nextInt(_unreservedChars.length)]);
    }
    return buffer.toString();
  }

  /// Generates an opaque CSRF protection `state` token (32 URL-safe chars).
  static String generateState({int length = 32, Random? random}) {
    final safeLength = length.clamp(16, 64).toInt();
    final rng = random ?? Random.secure();
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
    final buffer = StringBuffer();
    for (var i = 0; i < safeLength; i++) {
      buffer.write(chars[rng.nextInt(chars.length)]);
    }
    return buffer.toString();
  }

  /// Computes RFC 7636 `S256` Base64URL-without-padding code challenge.
  static String computeCodeChallenge(String codeVerifier) {
    final digest = sha256.convert(ascii.encode(codeVerifier));
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  /// Builds the Spotify OAuth PKCE authorization URI (NO `client_secret`).
  static Uri buildAuthorizeUri({
    required String clientId,
    String redirectUri = defaultRedirectUri,
    required String codeChallenge,
    required String state,
    List<String> scopes = defaultScopes,
  }) {
    final cleanId = clientId.trim();
    if (cleanId.isEmpty) {
      throw ArgumentError('Spotify Client ID cannot be empty');
    }
    return Uri.parse(authorizeEndpoint).replace(
      queryParameters: {
        'response_type': 'code',
        'client_id': cleanId,
        'scope': scopes.join(' '),
        'redirect_uri': redirectUri,
        'code_challenge_method': 'S256',
        'code_challenge': codeChallenge,
        'state': state,
      },
    );
  }

  /// Builds the form-encoded body for authorization code token exchange.
  /// Strictly excludes `client_secret`.
  static Map<String, String> buildTokenExchangeBody({
    required String clientId,
    required String code,
    required String redirectUri,
    required String codeVerifier,
  }) {
    return {
      'grant_type': 'authorization_code',
      'client_id': clientId.trim(),
      'code': code.trim(),
      'redirect_uri': redirectUri,
      'code_verifier': codeVerifier,
    };
  }

  /// Builds the form-encoded body for refreshing a PKCE access token.
  /// Strictly excludes `client_secret`.
  static Map<String, String> buildRefreshTokenBody({
    required String clientId,
    required String refreshToken,
  }) {
    return {
      'grant_type': 'refresh_token',
      'client_id': clientId.trim(),
      'refresh_token': refreshToken,
    };
  }

  /// Extracts `(code, state)` from a Spotify callback URI or returns `null`
  /// when error or missing parameters occur.
  static ({String code, String state})? parseCallbackUri(
    Uri uri, {
    required String expectedState,
  }) {
    final error = uri.queryParameters['error'];
    if (error != null && error.isNotEmpty) return null;
    final code = uri.queryParameters['code'];
    final state = uri.queryParameters['state'];
    if (code == null || code.isEmpty || state == null || state.isEmpty) {
      return null;
    }
    if (state != expectedState) return null;
    return (code: code, state: state);
  }
}
