import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'spotify_controller.dart';
import 'spotify_service.dart';

/// Compact Spotify mini-player inside `LiveWorkoutScreen`.
///
/// - When connected via OAuth PKCE (Premium): shows current track + Play/Pause/Next.
/// - Always (Day 1, no account or Client ID needed): 1-tap workout playlist
///   pills launching `spotify:playlist:...` deep links.
class SpotifyMiniPlayer extends ConsumerWidget {
  const SpotifyMiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(spotifyControllerProvider);
    final controller = ref.read(spotifyControllerProvider.notifier);
    final playback = state.playback;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.semanticFeelSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  color: AppColors.semanticFeelText,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playback?.trackTitle ?? 'Spotify Workout',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      playback?.artistName ??
                          (state.isConnected && !state.isPremiumLimited
                              ? 'Prêt à piloter la lecture'
                              : 'Playlists en 1 tap · deep link'),
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (state.isConnected && !state.isPremiumLimited) ...[
                IconButton(
                  tooltip: (playback?.isPlaying ?? false) ? 'Pause' : 'Lecture',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: controller.togglePlayPause,
                  icon: Icon(
                    (playback?.isPlaying ?? false)
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_filled_rounded,
                    color: AppColors.inkPrimary,
                    size: 30,
                  ),
                ),
                IconButton(
                  tooltip: 'Morceau suivant',
                  constraints: const BoxConstraints(
                    minWidth: AppTokens.minTouchTarget,
                    minHeight: AppTokens.minTouchTarget,
                  ),
                  onPressed: controller.nextTrack,
                  icon: const Icon(
                    Icons.skip_next_rounded,
                    color: AppColors.inkPrimary,
                    size: 24,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final playlist in kWorkoutPlaylists) ...[
                  Semantics(
                    button: true,
                    excludeSemantics: true,
                    label: 'Ouvrir playlist Spotify ${playlist.labelFr}',
                    child: Material(
                      color: AppColors.surfacePill,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          AppTokens.radiusPill,
                        ),
                        onTap: () => controller.openPlaylist(playlist),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: AppTokens.minTouchTarget,
                            minWidth: 60,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.play_arrow_rounded,
                                size: 16,
                                color: AppColors.inkPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                playlist.labelFr,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (playlist != kWorkoutPlaylists.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          if (state.statusMessage != null &&
              state.statusMessage!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                state.statusMessage!,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
