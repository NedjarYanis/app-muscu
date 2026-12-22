import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/exercise_media_cache.dart';
import '../../domain/exercise_definition.dart';

/// Hybrid zero-lag exercise animation viewer.
///
/// - For the 100 bundled Basic-Fit exercises (`gifAsset != null`): renders the
///   offline WebP instantly via `Image.asset` (0 ms, 100 % offline).
/// - For the 1,223 extended exercises (`gifUrl != null`): streams once from
///   jsDelivr CDN `@v1.1.0` via `CachedNetworkImage` backed by the dedicated
///   persistent disk cache (`ExerciseMediaCacheManager`, 90 days / 400 files),
///   with an Apple Kinetic `#EFEFF4` placeholder and offline fallback card.
class ExerciseMediaView extends StatelessWidget {
  const ExerciseMediaView({
    super.key,
    required this.exercise,
    this.fit = BoxFit.contain,
    this.showOfflineLabel = true,
  });

  final ExerciseDefinition exercise;
  final BoxFit fit;
  final bool showOfflineLabel;

  @override
  Widget build(BuildContext context) {
    final localPath = exercise.localAssetPath;
    if (localPath != null) {
      return Image.asset(
        localPath,
        fit: fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _MediaFallback(
          icon: Icons.fitness_center_rounded,
          label: showOfflineLabel ? 'Visuel indisponible' : null,
        ),
      );
    }

    final remoteUrl = exercise.remoteGifUrl;
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: remoteUrl,
        cacheManager: ExerciseMediaCacheManager.instance,
        fit: fit,
        filterQuality: FilterQuality.medium,
        fadeInDuration: const Duration(milliseconds: 160),
        placeholder: (_, _) => const _MediaPlaceholder(),
        errorWidget: (_, _, _) => _MediaFallback(
          icon: Icons.wifi_off_rounded,
          label: showOfflineLabel
              ? 'Hors-ligne · Connexion requise pour charger l\'animation'
              : null,
        ),
      );
    }

    return _MediaFallback(
      icon: Icons.fitness_center_rounded,
      label: showOfflineLabel ? 'Animation indisponible' : null,
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceStudio,
        borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
      ),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: AppColors.inkMuted,
        ),
      ),
    );
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({required this.icon, this.label});

  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceStudio,
        borderRadius: BorderRadius.circular(AppTokens.radiusSubcard),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: AppColors.inkMuted),
          if (label != null) ...[
            const SizedBox(height: 8),
            Text(
              label!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.inkSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
