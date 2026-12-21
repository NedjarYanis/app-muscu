import 'dart:convert';

import 'package:http/http.dart' as http;

import 'spotify_pkce.dart';

/// Curated workout playlist accessible via deep link on Day 1 (no Premium required).
class WorkoutPlaylist {
  const WorkoutPlaylist({
    required this.id,
    required this.labelFr,
    required this.spotifyPlaylistId,
  });

  final String id;
  final String labelFr;
  final String spotifyPlaylistId;

  Uri get deepLinkUri => Uri.parse('spotify:playlist:$spotifyPlaylistId');
  Uri get webFallbackUri =>
      Uri.parse('https://open.spotify.com/playlist/$spotifyPlaylistId');
}

/// Curated workout playlists matching training splits.
const List<WorkoutPlaylist> kWorkoutPlaylists = [
  WorkoutPlaylist(
    id: 'push',
    labelFr: 'Push',
    spotifyPlaylistId: '37i9dQZF1DX76Wlfdnj7AP', // Beast Mode
  ),
  WorkoutPlaylist(
    id: 'pull',
    labelFr: 'Pull',
    spotifyPlaylistId: '37i9dQZF1DX0XUsuxWHRQd', // RapCaviar
  ),
  WorkoutPlaylist(
    id: 'legs',
    labelFr: 'Legs',
    spotifyPlaylistId: '37i9dQZF1DWUSyphfcc6aL', // Power Workout
  ),
  WorkoutPlaylist(
    id: 'pr',
    labelFr: 'PR',
    spotifyPlaylistId: '37i9dQZF1DX70RN3TfWWJh', // Workout
  ),
];

/// Current Spotify playback metadata returned by Web API.
class SpotifyPlaybackInfo {
  const SpotifyPlaybackInfo({
    required this.trackTitle,
    required this.artistName,
    required this.isPlaying,
  });

  final String trackTitle;
  final String artistName;
  final bool isPlaying;
}

/// Outcome of a Spotify Web API call with graceful Premium/device handling.
enum SpotifyApiStatus {
  ok,
  premiumRequired,
  noActiveDevice,
  unauthorized,
  error,
}

class SpotifyApiResult<T> {
  const SpotifyApiResult({required this.status, this.data, this.message});

  final SpotifyApiStatus status;
  final T? data;
  final String? message;
}

/// Lightweight HTTP client for Spotify OAuth PKCE & Web API playback controls.
/// Strictly zero `client_secret`.
class SpotifyService {
  SpotifyService({http.Client? client}) : _client = client ?? http.Client();

  static const String _apiBase = 'https://api.spotify.com/v1/me/player';
  final http.Client _client;

  void dispose() {
    _client.close();
  }

  Future<({String accessToken, String? refreshToken, int expiresIn})>
  exchangeCode({
    required String clientId,
    required String code,
    required String codeVerifier,
    String redirectUri = SpotifyPkce.defaultRedirectUri,
  }) async {
    final response = await _client.post(
      Uri.parse(SpotifyPkce.tokenEndpoint),
      headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
      body: SpotifyPkce.buildTokenExchangeBody(
        clientId: clientId,
        code: code,
        redirectUri: redirectUri,
        codeVerifier: codeVerifier,
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Spotify OAuth (${response.statusCode})');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final accessToken = json['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Spotify token manquant dans la réponse.');
    }
    return (
      accessToken: accessToken,
      refreshToken: json['refresh_token'] as String?,
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 3600,
    );
  }

  Future<({String accessToken, String? refreshToken, int expiresIn})>
  refreshAccessToken({
    required String clientId,
    required String refreshToken,
  }) async {
    final response = await _client.post(
      Uri.parse(SpotifyPkce.tokenEndpoint),
      headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
      body: SpotifyPkce.buildRefreshTokenBody(
        clientId: clientId,
        refreshToken: refreshToken,
      ),
    );
    if (response.statusCode != 200) {
      throw Exception('Spotify refresh (${response.statusCode})');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final accessToken = json['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Spotify access_token manquant.');
    }
    return (
      accessToken: accessToken,
      refreshToken: json['refresh_token'] as String?,
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 3600,
    );
  }

  Future<SpotifyApiResult<SpotifyPlaybackInfo?>> fetchCurrentlyPlaying(
    String accessToken,
  ) async {
    try {
      final response = await _client.get(
        Uri.parse('$_apiBase/currently-playing'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.statusCode == 204) {
        return const SpotifyApiResult(status: SpotifyApiStatus.ok, data: null);
      }
      if (response.statusCode == 401) {
        return const SpotifyApiResult(status: SpotifyApiStatus.unauthorized);
      }
      if (response.statusCode == 403) {
        return const SpotifyApiResult(
          status: SpotifyApiStatus.premiumRequired,
          message: 'Contrôles directs réservés à Spotify Premium.',
        );
      }
      if (response.statusCode != 200) {
        return const SpotifyApiResult(status: SpotifyApiStatus.error);
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final item = json['item'] as Map<String, dynamic>?;
      if (item == null) {
        return const SpotifyApiResult(status: SpotifyApiStatus.ok, data: null);
      }
      final artists = (item['artists'] as List<dynamic>?)
          ?.whereType<Map<String, dynamic>>()
          .map((a) => a['name']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .join(', ');
      return SpotifyApiResult(
        status: SpotifyApiStatus.ok,
        data: SpotifyPlaybackInfo(
          trackTitle: item['name']?.toString() ?? 'Lecture en cours',
          artistName: (artists != null && artists.isNotEmpty)
              ? artists
              : 'Spotify',
          isPlaying: json['is_playing'] == true,
        ),
      );
    } catch (_) {
      return const SpotifyApiResult(status: SpotifyApiStatus.error);
    }
  }

  Future<SpotifyApiResult<void>> play(String accessToken) =>
      _command(accessToken, 'PUT', '/play');

  Future<SpotifyApiResult<void>> pause(String accessToken) =>
      _command(accessToken, 'PUT', '/pause');

  Future<SpotifyApiResult<void>> nextTrack(String accessToken) =>
      _command(accessToken, 'POST', '/next');

  Future<SpotifyApiResult<void>> _command(
    String accessToken,
    String method,
    String path,
  ) async {
    try {
      final uri = Uri.parse('$_apiBase$path');
      final headers = {'Authorization': 'Bearer $accessToken'};
      final response = method == 'POST'
          ? await _client.post(uri, headers: headers)
          : await _client.put(uri, headers: headers);
      if (response.statusCode == 200 || response.statusCode == 204) {
        return const SpotifyApiResult(status: SpotifyApiStatus.ok);
      }
      if (response.statusCode == 401) {
        return const SpotifyApiResult(status: SpotifyApiStatus.unauthorized);
      }
      if (response.statusCode == 403) {
        return const SpotifyApiResult(
          status: SpotifyApiStatus.premiumRequired,
          message: 'Spotify Premium requis pour piloter la lecture.',
        );
      }
      if (response.statusCode == 404) {
        return const SpotifyApiResult(
          status: SpotifyApiStatus.noActiveDevice,
          message: 'Ouvre Spotify d\'abord sur ton téléphone.',
        );
      }
      return const SpotifyApiResult(
        status: SpotifyApiStatus.error,
        message: 'Commande Spotify indisponible.',
      );
    } catch (_) {
      return const SpotifyApiResult(
        status: SpotifyApiStatus.error,
        message: 'Réseau indisponible pour Spotify.',
      );
    }
  }
}
