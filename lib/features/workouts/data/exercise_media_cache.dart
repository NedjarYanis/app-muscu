import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/exercise_definition.dart';
import 'exercise_catalog_repository.dart';

/// Persistent disk cache dedicated to remote ExerciseGymGifsDB animations.
///
/// Bundled Basic-Fit WebP assets (100 exercises) never touch this cache; only
/// the 1,223 on-demand CDN GIFs are stored here (max 400 objects, 90 days)
/// so active workouts remain smooth and usable offline at the gym.
class ExerciseMediaCacheManager extends CacheManager with ImageCacheManager {
  ExerciseMediaCacheManager._()
    : super(
        Config(
          cacheKey,
          stalePeriod: const Duration(days: 90),
          maxNrOfCacheObjects: 400,
        ),
      );

  static const String cacheKey = 'exercise_gifs_cache_v1';

  static final ExerciseMediaCacheManager instance =
      ExerciseMediaCacheManager._();
}

/// Lightweight snapshot of the remote exercise animation disk cache.
class ExerciseCacheStats {
  const ExerciseCacheStats({required this.fileCount, required this.totalBytes});

  static const ExerciseCacheStats empty = ExerciseCacheStats(
    fileCount: 0,
    totalBytes: 0,
  );

  final int fileCount;
  final int totalBytes;

  String formatSizeFr() {
    if (totalBytes <= 0) return '0 Ko';
    if (totalBytes < 1024 * 1024) {
      return '${(totalBytes / 1024).toStringAsFixed(0)} Ko';
    }
    return '${(totalBytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} Mo';
  }
}

/// Coordinates silent background prefetching, cache inspection, and cleanup.
///
/// All operations fail silently when offline or in headless widget tests
/// (`MissingPluginException`) so workout UX is never interrupted.
class ExerciseMediaCacheService {
  ExerciseMediaCacheService({this._cacheManager});

  final CacheManager? _cacheManager;

  CacheManager get cacheManager =>
      _cacheManager ?? ExerciseMediaCacheManager.instance;

  /// Silently prefetches remote GIFs for the given [exercises] with bounded
  /// concurrency (`2` concurrent downloads) so network bandwidth and UI stay smooth.
  Future<void> prefetchExercises(
    Iterable<ExerciseDefinition> exercises, {
    int maxConcurrency = 2,
  }) async {
    final urls = <String>[];
    final seen = <String>{};
    for (final ex in exercises) {
      if (ex.isOfflineBundled) continue;
      final url = ex.remoteGifUrl;
      if (url != null && url.isNotEmpty && seen.add(url)) {
        urls.add(url);
      }
    }
    if (urls.isEmpty) return;

    var cursor = 0;
    Future<void> worker() async {
      while (cursor < urls.length) {
        final idx = cursor++;
        final url = urls[idx];
        try {
          await cacheManager.getSingleFile(url);
        } catch (_) {
          // Offline or test environment: skip silently.
        }
      }
    }

    final workerCount = urls.length < maxConcurrency
        ? urls.length
        : maxConcurrency;
    await Future.wait([for (var i = 0; i < workerCount; i++) worker()]);
  }

  /// Resolves exercise IDs from [catalogRepo] and prefetches any remote GIFs.
  Future<void> prefetchExerciseIds(
    Iterable<String> ids,
    ExerciseCatalogRepository catalogRepo,
  ) async {
    try {
      final index = await catalogRepo.loadIndex();
      final exercises = <ExerciseDefinition>[];
      for (final id in ids) {
        final ex = index.byId[id];
        if (ex != null) exercises.add(ex);
      }
      await prefetchExercises(exercises);
    } catch (_) {
      // Never block program save or workout start.
    }
  }

  /// Computes current disk usage of the dedicated exercise GIF cache folder.
  Future<ExerciseCacheStats> computeCacheStats() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory(
        '${tempDir.path}${Platform.pathSeparator}${ExerciseMediaCacheManager.cacheKey}',
      );
      if (!cacheDir.existsSync()) return ExerciseCacheStats.empty;

      var count = 0;
      var bytes = 0;
      await for (final entity in cacheDir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          count++;
          bytes += await entity.length();
        }
      }
      return ExerciseCacheStats(fileCount: count, totalBytes: bytes);
    } catch (_) {
      return ExerciseCacheStats.empty;
    }
  }

  /// Empties both the disk cache and in-memory Flutter image cache.
  Future<void> clearCache() async {
    try {
      await cacheManager.emptyCache();
    } catch (_) {
      // Ignore in headless tests without platform plugins.
    }
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {
      // Safe fallback.
    }
  }
}

final exerciseMediaCacheServiceProvider = Provider<ExerciseMediaCacheService>(
  (ref) => ExerciseMediaCacheService(),
);
