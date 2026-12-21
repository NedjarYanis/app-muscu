import 'package:app_muscu/features/integrations/basic_fit/basic_fit_controller.dart';
import 'package:app_muscu/features/integrations/spotify/spotify_pkce.dart';
import 'package:app_muscu/features/rpg_social/data/rpg_social_repository.dart';
import 'package:app_muscu/features/rpg_social/domain/rpg_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Spotify OAuth PKCE (zero client secret)', () {
    test('matches RFC 7636 S256 test vector', () {
      // RFC 7636 Appendix B test vector
      const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
      const expectedChallenge = 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM';
      expect(SpotifyPkce.computeCodeChallenge(verifier), expectedChallenge);
    });

    test(
      'generates valid verifier and authorize URI without client_secret',
      () {
        final verifier = SpotifyPkce.generateCodeVerifier();
        expect(verifier.length, 64);
        final state = SpotifyPkce.generateState();
        expect(state.length, 32);
        final challenge = SpotifyPkce.computeCodeChallenge(verifier);

        final uri = SpotifyPkce.buildAuthorizeUri(
          clientId: 'abc123clientid',
          codeChallenge: challenge,
          state: state,
        );
        expect(uri.host, 'accounts.spotify.com');
        expect(uri.queryParameters['code_challenge_method'], 'S256');
        expect(uri.queryParameters['code_challenge'], challenge);
        expect(uri.queryParameters['client_secret'], isNull);

        final body = SpotifyPkce.buildTokenExchangeBody(
          clientId: 'abc123clientid',
          code: 'auth_code_xyz',
          redirectUri: SpotifyPkce.defaultRedirectUri,
          codeVerifier: verifier,
        );
        expect(body.containsKey('client_secret'), isFalse);
        expect(body['code_verifier'], verifier);
        expect(body['grant_type'], 'authorization_code');
      },
    );

    test('parseCallbackUri rejects state mismatch and errors', () {
      final goodUri = Uri.parse(
        'appmuscu://spotify-callback?code=ok123&state=expected_state',
      );
      expect(
        SpotifyPkce.parseCallbackUri(
          goodUri,
          expectedState: 'expected_state',
        )?.code,
        'ok123',
      );
      expect(
        SpotifyPkce.parseCallbackUri(goodUri, expectedState: 'wrong_state'),
        isNull,
      );
      final errUri = Uri.parse(
        'appmuscu://spotify-callback?error=access_denied&state=expected_state',
      );
      expect(
        SpotifyPkce.parseCallbackUri(errUri, expectedState: 'expected_state'),
        isNull,
      );
    });
  });

  group('Basic-Fit check-in/out & 3h expiry', () {
    test('increments visits, streak, and accumulates gym minutes', () {
      const initial = BasicFitState();
      final checkInTime = DateTime.utc(2026, 12, 20, 17, 0);
      final checkedIn = BasicFitController.computeToggleTransition(
        current: initial,
        nowUtc: checkInTime,
      );
      expect(checkedIn.isAtGym, isTrue);
      expect(checkedIn.visits, 1);
      expect(checkedIn.streakDays, 1);
      expect(checkedIn.isCurrentlyAtGym(nowUtc: checkInTime), isTrue);

      // Expired visually after > 3 hours
      expect(
        checkedIn.isCurrentlyAtGym(
          nowUtc: checkInTime.add(const Duration(hours: 3, minutes: 5)),
        ),
        isFalse,
      );

      // Check-out after 65 minutes
      final checkedOut = BasicFitController.computeToggleTransition(
        current: checkedIn,
        nowUtc: checkInTime.add(const Duration(minutes: 65)),
      );
      expect(checkedOut.isAtGym, isFalse);
      expect(checkedOut.visits, 1);
      expect(checkedOut.totalMinutes, 65);

      // Next-day check-in increments streak to 2
      final nextDayIn = BasicFitController.computeToggleTransition(
        current: checkedOut,
        nowUtc: checkInTime.add(const Duration(days: 1)),
      );
      expect(nextDayIn.visits, 2);
      expect(nextDayIn.streakDays, 2);
    });
  });

  group('Guild invite token & member presence expiry', () {
    test('generates 22-char Base64URL 128-bit invite tokens', () {
      final token = RpgSocialRepository.generateInviteToken();
      expect(token.length, 22);
      expect(RpgSocialRepository.isValidInviteToken(token), isTrue);
      expect(RpgSocialRepository.isValidInviteToken('123456'), isFalse);
    });

    test('GuildMemberSnapshot enforces 3-hour gym status expiry', () {
      final now = DateTime.utc(2026, 12, 21, 18);
      final fresh = GuildMemberSnapshot(
        uid: 'u1',
        displayName: 'Yanis',
        isAtGym: true,
        gymStatusUpdatedAt: now
            .subtract(const Duration(minutes: 45))
            .toIso8601String(),
        updatedAt: now.toIso8601String(),
      );
      final stale = fresh.copyWith(
        gymStatusUpdatedAt: now
            .subtract(const Duration(hours: 4))
            .toIso8601String(),
      );
      expect(fresh.isCurrentlyAtGym(nowUtc: now), isTrue);
      expect(stale.isCurrentlyAtGym(nowUtc: now), isFalse);
    });
  });
}
