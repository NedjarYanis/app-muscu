import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/nutrition_models.dart';
import 'nutrition_local_store.dart';
import 'open_food_facts_client.dart';

/// Economic Spark-safe food resolution and daily nutrition log repository.
///
/// Barcode resolution chain:
/// 1. Local cache (`NutritionLocalStore`) — 0 Firestore reads, 0 HTTP calls.
/// 2. Firestore `community_foods/{barcode}` (`Source.cache` first, then server).
/// 3. Open Food Facts v2 API -> cached locally + auto-saved to `community_foods`.
/// 4. Returns `null` so UI offers Gemini Photo AI scan or manual entry.
class NutritionRepository {
  NutritionRepository({
    this._firestore,
    required this._localStore,
    required this._offClient,
  });

  final FirebaseFirestore? _firestore;
  final NutritionLocalStore _localStore;
  final OpenFoodFactsClient _offClient;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  /// Resolves a barcode following the cheapest-source-first chain.
  Future<FoodItem?> resolveBarcode(
    String rawBarcode, {
    String? uid,
    bool syncToCloud = false,
  }) async {
    final barcode = OpenFoodFactsClient.sanitizeBarcode(rawBarcode);
    if (barcode.length < 4 || barcode.length > 64) return null;

    // 1. Local cache hit
    final cached = await _localStore.getFoodByBarcode(barcode);
    if (cached != null) return cached;

    // 2. Shared Firestore community_foods/{barcode}
    var knownAbsentInCloud = false;
    if (syncToCloud) {
      final community = await _fetchCommunityFood(barcode);
      if (community != null) {
        await _localStore.cacheFood(community);
        return community;
      }
      knownAbsentInCloud = true;
    }

    // 3. Open Food Facts v2 API
    try {
      final offItem = await _offClient.fetchByBarcode(barcode);
      if (offItem != null) {
        await _localStore.cacheFood(offItem);
        if (syncToCloud &&
            uid != null &&
            uid.isNotEmpty &&
            uid != 'local-preview') {
          await saveCommunityFood(
            offItem,
            uid: uid,
            syncToCloud: true,
            knownAbsent: knownAbsentInCloud,
          );
        }
        return offItem;
      }
    } catch (_) {
      // Network timeout/offline: fall through cleanly to Gemini/manual.
    }

    return null;
  }

  /// Searches local cache first, then Open Food Facts Search-a-licious.
  Future<List<FoodItem>> searchFoods(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return _localStore.getRecentFoods();
    }

    final localHits = await _localStore.searchCachedFoods(trimmed);
    if (trimmed.length < 2) return localHits;

    try {
      final offHits = await _offClient.searchProducts(trimmed, pageSize: 12);
      final seen = <String>{
        for (final item in localHits) item.barcode ?? item.id,
      };
      final merged = [...localHits];
      for (final hit in offHits) {
        final key = hit.barcode ?? hit.id;
        if (seen.add(key)) merged.add(hit);
      }
      return merged;
    } catch (_) {
      return localHits;
    }
  }

  /// Caches a food item locally and best-effort saves to `community_foods`.
  ///
  /// Strictly respects the anti-overwrite Firestore rule:
  /// - `createdBy == request.auth.uid`
  /// - `verified == false`
  /// - Never crashes on `permission-denied` if another user already owns it.
  Future<void> saveCommunityFood(
    FoodItem item, {
    required String? uid,
    required bool syncToCloud,
    bool knownAbsent = false,
  }) async {
    final docId = (item.barcode != null && item.barcode!.trim().isNotEmpty)
        ? OpenFoodFactsClient.sanitizeBarcode(item.barcode!)
        : item.id.trim();
    if (docId.isEmpty) return;

    final now = DateTime.now().toIso8601String();
    final normalized = item.copyWith(
      id: docId,
      barcode: (item.barcode != null && item.barcode!.trim().isNotEmpty)
          ? docId
          : null,
      servingQuantityG: item.servingQuantityG.clamp(1.0, 5000.0).toDouble(),
      caloriesPer100g: item.caloriesPer100g.clamp(0.0, 950.0).toDouble(),
      proteinPer100g: item.proteinPer100g.clamp(0.0, 100.0).toDouble(),
      carbsPer100g: item.carbsPer100g.clamp(0.0, 100.0).toDouble(),
      fatPer100g: item.fatPer100g.clamp(0.0, 100.0).toDouble(),
      createdBy: uid ?? item.createdBy,
      verified: false,
      createdAt: item.createdAt ?? now,
      updatedAt: now,
    );

    await _localStore.cacheFood(normalized);

    if (!syncToCloud || uid == null || uid.isEmpty || uid == 'local-preview') {
      return;
    }

    try {
      final docRef = _db.collection('community_foods').doc(docId);
      if (!knownAbsent) {
        final existing = await docRef.get(
          const GetOptions(source: Source.server),
        );
        if (existing.exists) {
          // Respect anti-overwrite rule: never overwrite another user's or verified entry.
          return;
        }
      }

      final payload = <String, Object?>{
        'id': docId,
        'barcode': normalized.barcode,
        'name': _truncate(normalized.name, 160),
        'brand': _truncateOptional(normalized.brand, 120),
        'servingSizeLabel': _truncateOptional(normalized.servingSizeLabel, 80),
        'servingQuantityG': normalized.servingQuantityG,
        'caloriesPer100g': normalized.caloriesPer100g,
        'proteinPer100g': normalized.proteinPer100g,
        'carbsPer100g': normalized.carbsPer100g,
        'fatPer100g': normalized.fatPer100g,
        'fiberPer100g': normalized.fiberPer100g?.clamp(0.0, 100.0),
        'sugarsPer100g': normalized.sugarsPer100g?.clamp(0.0, 100.0),
        'saltPer100g': normalized.saltPer100g?.clamp(0.0, 100.0),
        'imageUrl': _truncateOptional(normalized.imageUrl, 500),
        'source': normalized.source.firestoreValue,
        'createdBy': uid,
        'verified': false,
        'createdAt': now,
        'updatedAt': now,
      };
      await docRef.set(payload);
    } catch (_) {
      // Offline / rule conflict / permission-denied: local cache remains intact.
    }
  }

  Future<FoodItem?> _fetchCommunityFood(String barcode) async {
    final docRef = _db.collection('community_foods').doc(barcode);
    try {
      var snap = await docRef.get(const GetOptions(source: Source.cache));
      if (!snap.exists) {
        snap = await docRef.get();
      }
      final data = snap.data();
      if (!snap.exists || data == null) return null;
      return FoodItem.fromJson(data.map(MapEntry.new));
    } catch (_) {
      return null;
    }
  }

  Future<DailyNutritionLog> loadDailyLog(
    String dateId, {
    String? uid,
    bool syncToCloud = false,
    double? defaultWeightKg,
  }) async {
    final local = await _localStore.loadDailyLog(dateId);
    if (local != null) return local.recomputeMacros();

    if (syncToCloud &&
        uid != null &&
        uid.isNotEmpty &&
        uid != 'local-preview') {
      final docRef = _db
          .collection('users')
          .doc(uid)
          .collection('nutrition_logs')
          .doc(dateId);
      try {
        var snap = await docRef.get(const GetOptions(source: Source.cache));
        if (!snap.exists) {
          snap = await docRef.get();
        }
        final data = snap.data();
        if (snap.exists && data != null) {
          final remote = DailyNutritionLog.fromJson(data.map(MapEntry.new))
              .recomputeMacros();
          await _localStore.saveDailyLog(remote);
          return remote;
        }
      } catch (_) {
        // Offline fallback below.
      }
    }

    return DailyNutritionLog(
      dateId: dateId,
      weightKg: defaultWeightKg,
      updatedAt: DateTime.now().toIso8601String(),
    ).recomputeMacros();
  }

  Future<void> saveDailyLog(
    DailyNutritionLog log, {
    String? uid,
    bool syncToCloud = false,
  }) async {
    final normalized = log.recomputeMacros().copyWith(
      waterMl: log.waterMl.clamp(0, 15000),
      waterGoalMl: log.waterGoalMl.clamp(500, 10000),
      caloriesBurned: log.caloriesBurned.clamp(0.0, 10000.0).toDouble(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    await _localStore.saveDailyLog(normalized);

    if (!syncToCloud || uid == null || uid.isEmpty || uid == 'local-preview') {
      return;
    }

    try {
      final docRef = _db
          .collection('users')
          .doc(uid)
          .collection('nutrition_logs')
          .doc(normalized.dateId);
      await docRef.set(normalized.toJson());
    } catch (_) {
      // Queued locally by Firestore persistenceEnabled or retried later.
    }
  }

  Future<List<DailyNutritionLog>> loadRecentLogs({int limit = 35}) {
    return _localStore.loadRecentLogs(limit: limit);
  }

  Future<double> loadAdaptiveOffsetKcal() =>
      _localStore.loadAdaptiveOffsetKcal();

  Future<DateTime?> loadLastCalibrationDate() =>
      _localStore.loadLastCalibrationDate();

  Future<void> saveAdaptiveCalibration({
    required double offsetKcal,
    required DateTime calibrationDate,
  }) => _localStore.saveAdaptiveCalibration(
    offsetKcal: offsetKcal,
    calibrationDate: calibrationDate,
  );

  static String _truncate(String value, int maxLen) {
    final trimmed = value.trim();
    if (trimmed.length <= maxLen) return trimmed;
    return trimmed.substring(0, maxLen);
  }

  static String? _truncateOptional(String? value, int maxLen) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length <= maxLen ? trimmed : trimmed.substring(0, maxLen);
  }
}

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository(
    localStore: ref.watch(nutritionLocalStoreProvider),
    offClient: ref.watch(openFoodFactsClientProvider),
  );
});
