import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'spotify_pkce.dart';
import 'spotify_service.dart';
import 'spotify_token_storage.dart';

class SpotifyState {
  const SpotifyState({
    this.clientId,
    this.isConnected = false,
    this.isBusy = false,
    this.isPremiumLimited = false,
    this.playback,
    this.statusMessage,
  });

  final String? clientId;
  final bool isConnected;
  final bool isBusy;
  final bool isPremiumLimited;
  final SpotifyPlaybackInfo? playback;
  final String? statusMessage;

  SpotifyState copyWith({
    String? clientId,
    bool clearClientId = false,
    bool? isConnected,
    bool? isBusy,
    bool? isPremiumLimited,
    SpotifyPlaybackInfo? playback,
    bool clearPlayback = false,
    String? statusMessage,
    bool clearMessage = false,
  }) {
    return SpotifyState(
      clientId: clearClientId ? null : (clientId ?? this.clientId),
      isConnected: isConnected ?? this.isConnected,
      isBusy: isBusy ?? this.isBusy,
      isPremiumLimited: isPremiumLimited ?? this.isPremiumLimited,
      playback: clearPlayback ? null : (playback ?? this.playback),
      statusMessage: clearMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }
}

/// Manages Spotify PKCE connection (optional Client ID, zero client secret)
/// and Day-1 deep link launching for workout playlists.
class SpotifyController extends Notifier<SpotifyState> {
  late final SpotifyService _service;

  @override
  SpotifyState build() {
    _service = SpotifyService();
    ref.onDispose(_service.dispose);
    _hydrate();
    return const SpotifyState();
  }

  Future<void> _hydrate() async {
    final storage = ref.read(spotifyTokenStorageProvider);
    final clientId = await storage.readClientId();
    final tokens = await storage.readTokens();
    state = state.copyWith(
      clientId: clientId,
      isConnected: tokens != null,
      clearClientId: clientId == null,
    );
    if (tokens != null) {
      await refreshCurrentTrack();
    }
  }

  Future<void> saveClientId(String clientId) async {
    final clean = clientId.trim();
    await ref.read(spotifyTokenStorageProvider).saveClientId(clean);
    state = state.copyWith(
      clientId: clean.isEmpty ? null : clean,
      clearClientId: clean.isEmpty,
      statusMessage: clean.isEmpty
          ? 'Client ID Spotify retiré.'
          : 'Client ID Spotify enregistré localement.',
    );
  }

  Future<bool> startPkceAuth() async {
    final clientId = state.clientId;
    if (clientId == null || clientId.isEmpty) {
      state = state.copyWith(
        statusMessage: 'Renseigne ton Client ID Spotify dans Réglages.',
      );
      return false;
    }
    final verifier = SpotifyPkce.generateCodeVerifier();
    final stateToken = SpotifyPkce.generateState();
    final challenge = SpotifyPkce.computeCodeChallenge(verifier);
    await ref
        .read(spotifyTokenStorageProvider)
        .savePendingPkce(codeVerifier: verifier, state: stateToken);
    final uri = SpotifyPkce.buildAuthorizeUri(
      clientId: clientId,
      codeChallenge: challenge,
      state: stateToken,
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      state = state.copyWith(
        statusMessage: 'Impossible d\'ouvrir l\'écran de connexion Spotify.',
      );
      return false;
    }
  }

  Future<bool> handleAuthCallback(Uri callbackUri) async {
    final storage = ref.read(spotifyTokenStorageProvider);
    final clientId = state.clientId ?? await storage.readClientId();
    final pending = await storage.readPendingPkce();
    if (clientId == null || pending == null) {
      state = state.copyWith(
        statusMessage: 'Session PKCE expirée. Relance la connexion.',
      );
      return false;
    }
    final parsed = SpotifyPkce.parseCallbackUri(
      callbackUri,
      expectedState: pending.state,
    );
    if (parsed == null) {
      await storage.clearPendingPkce();
      state = state.copyWith(
        statusMessage: 'Connexion Spotify annulée ou invalide.',
      );
      return false;
    }
    state = state.copyWith(isBusy: true, clearMessage: true);
    try {
      final result = await _service.exchangeCode(
        clientId: clientId,
        code: parsed.code,
        codeVerifier: pending.verifier,
      );
      await storage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
        expiresInSeconds: result.expiresIn,
      );
      await storage.clearPendingPkce();
      state = state.copyWith(
        isConnected: true,
        isBusy: false,
        isPremiumLimited: false,
        statusMessage: 'Spotify connecté via PKCE.',
      );
      await refreshCurrentTrack();
      return true;
    } catch (_) {
      await storage.clearPendingPkce();
      state = state.copyWith(
        isBusy: false,
        statusMessage: 'Échec de l\'échange PKCE avec Spotify.',
      );
      return false;
    }
  }

  Future<void> disconnect() async {
    await ref.read(spotifyTokenStorageProvider).clearTokens();
    state = state.copyWith(
      isConnected: false,
      isPremiumLimited: false,
      clearPlayback: true,
      statusMessage: 'Spotify déconnecté.',
    );
  }

  Future<String?> _getValidAccessToken() async {
    final storage = ref.read(spotifyTokenStorageProvider);
    final tokens = await storage.readTokens();
    if (tokens == null) return null;
    final expiresAt = tokens.expiresAtUtc;
    final isExpired =
        expiresAt != null &&
        DateTime.now().toUtc().isAfter(
          expiresAt.subtract(const Duration(minutes: 1)),
        );
    if (!isExpired) return tokens.accessToken;

    final clientId = state.clientId ?? await storage.readClientId();
    if (clientId == null || tokens.refreshToken == null) return null;
    try {
      final refreshed = await _service.refreshAccessToken(
        clientId: clientId,
        refreshToken: tokens.refreshToken!,
      );
      await storage.saveTokens(
        accessToken: refreshed.accessToken,
        refreshToken: refreshed.refreshToken ?? tokens.refreshToken,
        expiresInSeconds: refreshed.expiresIn,
      );
      return refreshed.accessToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshCurrentTrack() async {
    final token = await _getValidAccessToken();
    if (token == null) return;
    final result = await _service.fetchCurrentlyPlaying(token);
    if (result.status == SpotifyApiStatus.ok) {
      state = state.copyWith(
        playback: result.data,
        clearPlayback: result.data == null,
        isPremiumLimited: false,
        clearMessage: true,
      );
    } else if (result.status == SpotifyApiStatus.premiumRequired) {
      state = state.copyWith(
        isPremiumLimited: true,
        statusMessage: result.message,
      );
    }
  }

  Future<void> togglePlayPause() async {
    final token = await _getValidAccessToken();
    if (token == null) {
      await openPlaylist(kWorkoutPlaylists.first);
      return;
    }
    final isPlaying = state.playback?.isPlaying ?? false;
    final result = isPlaying
        ? await _service.pause(token)
        : await _service.play(token);
    _applyCommandResult(result, optimisticPlaying: !isPlaying);
  }

  Future<void> nextTrack() async {
    final token = await _getValidAccessToken();
    if (token == null) return;
    final result = await _service.nextTrack(token);
    _applyCommandResult(result);
    if (result.status == SpotifyApiStatus.ok) {
      await refreshCurrentTrack();
    }
  }

  void _applyCommandResult(
    SpotifyApiResult<void> result, {
    bool? optimisticPlaying,
  }) {
    if (result.status == SpotifyApiStatus.ok) {
      final current = state.playback;
      if (optimisticPlaying != null && current != null) {
        state = state.copyWith(
          playback: SpotifyPlaybackInfo(
            trackTitle: current.trackTitle,
            artistName: current.artistName,
            isPlaying: optimisticPlaying,
          ),
          clearMessage: true,
        );
      }
      return;
    }
    if (result.status == SpotifyApiStatus.premiumRequired) {
      state = state.copyWith(
        isPremiumLimited: true,
        statusMessage: result.message,
      );
      return;
    }
    state = state.copyWith(statusMessage: result.message);
  }

  /// Launches a workout playlist in 1 tap via `spotify:playlist:...` deep link
  /// (works without Spotify Premium or Client ID).
  Future<bool> openPlaylist(WorkoutPlaylist playlist) async {
    try {
      if (await canLaunchUrl(playlist.deepLinkUri)) {
        return await launchUrl(
          playlist.deepLinkUri,
          mode: LaunchMode.externalApplication,
        );
      }
      return await launchUrl(
        playlist.webFallbackUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      state = state.copyWith(
        statusMessage: 'Impossible d\'ouvrir Spotify sur cet appareil.',
      );
      return false;
    }
  }
}

final spotifyControllerProvider =
    NotifierProvider<SpotifyController, SpotifyState>(SpotifyController.new);
