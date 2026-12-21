import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/nutrition_models.dart';

/// Lightweight local cache for Phase 2 Nutrition (Spark 0 € optimization).
///
/// Minimizes Firestore reads and Open Food Facts / Gemini API calls by caching
/// resolved barcodes, recent foods, recent daily logs, and EWMA calibration state.
class NutritionLocalStore {
  NutritionLocalStore({this._prefs});

  static const String _foodCacheKey = 'nutrition_food_cache_v1';
  static const String _recentFoodsKey = 'nutrition_recent_foods_v1';
  static const String _logIndexKey = 'nutrition_log_index_v1';
  static const String _logPrefix = 'nutrition_log_v1_';
  static const String _adaptiveOffsetKey = 'nutrition_adaptive_offset_kcal_v1';
  static const String _lastCalibrationDateKey = 'nutrition_last_calib_date_v1';

  static const int _maxFoodCacheSize = 200;
  static const int _maxRecentFoodsSize = 40;
  static const int _maxIndexedDays = 35;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<Map<String, FoodItem>> _loadFoodCacheMap() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_foodCacheKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, FoodItem>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map) {
          result[entry.key] = FoodItem.fromJson(
            Map<String, Object?>.from(entry.value as Map),
          );
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<FoodItem?> getFoodByBarcode(String barcode) async {
    final normalized = barcode.trim();
    if (normalized.isEmpty) return null;
    final cache = await _loadFoodCacheMap();
    return cache[normalized];
  }

  Future<void> cacheFood(FoodItem item) async {
    final prefs = await _getPrefs();
    final cache = await _loadFoodCacheMap();
    final key = (item.barcode != null && item.barcode!.trim().isNotEmpty)
        ? item.barcode!.trim()
        : item.id;

    cache.remove(key);
    cache[key] = item;
    while (cache.length > _maxFoodCacheSize) {
      cache.remove(cache.keys.first);
    }

    final encoded = <String, Object?>{
      for (final entry in cache.entries) entry.key: entry.value.toJson(),
    };
    await prefs.setString(_foodCacheKey, jsonEncode(encoded));
    await addRecentFood(item);
  }

  Future<List<FoodItem>> searchCachedFoods(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getRecentFoods();
    final cache = await _loadFoodCacheMap();
    return cache.values
        .where((item) {
          final hay = '${item.name} ${item.brand ?? ''} ${item.barcode ?? ''}'
              .toLowerCase();
          return hay.contains(q);
        })
        .take(20)
        .toList();
  }

  Future<void> addRecentFood(FoodItem item) async {
    final prefs = await _getPrefs();
    final recents = await getRecentFoods();
    final updated = [
      item,
      ...recents.where(
        (existing) =>
            existing.id != item.id &&
            (item.barcode == null || existing.barcode != item.barcode),
      ),
    ];
    final bounded = updated.take(_maxRecentFoodsSize).toList();
    await prefs.setString(
      _recentFoodsKey,
      jsonEncode(bounded.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<FoodItem>> getRecentFoods() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_recentFoodsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map>()
          .map((m) => FoodItem.fromJson(Map<String, Object?>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<DailyNutritionLog?> loadDailyLog(String dateId) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString('$_logPrefix$dateId');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return DailyNutritionLog.fromJson(Map<String, Object?>.from(decoded));
    } catch (_) {
      await prefs.remove('$_logPrefix$dateId');
      return null;
    }
  }

  Future<void> saveDailyLog(DailyNutritionLog log) async {
    final prefs = await _getPrefs();
    await prefs.setString('$_logPrefix${log.dateId}', jsonEncode(log.toJson()));

    final index = [...(prefs.getStringList(_logIndexKey) ?? const <String>[])];
    if (!index.contains(log.dateId)) {
      index.add(log.dateId);
      index.sort();
      while (index.length > _maxIndexedDays) {
        final removed = index.removeAt(0);
        await prefs.remove('$_logPrefix$removed');
      }
      await prefs.setStringList(_logIndexKey, index);
    }
  }

  Future<List<DailyNutritionLog>> loadRecentLogs({int limit = 35}) async {
    final prefs = await _getPrefs();
    final index = [...(prefs.getStringList(_logIndexKey) ?? const <String>[])]
      ..sort();
    final selected = index.length > limit
        ? index.sublist(index.length - limit)
        : index;
    final logs = <DailyNutritionLog>[];
    for (final dateId in selected) {
      final log = await loadDailyLog(dateId);
      if (log != null) logs.add(log);
    }
    return logs;
  }

  Future<double> loadAdaptiveOffsetKcal() async {
    final prefs = await _getPrefs();
    return prefs.getDouble(_adaptiveOffsetKey) ?? 0.0;
  }

  Future<DateTime?> loadLastCalibrationDate() async {
    final prefs = await _getPrefs();
    final dateId = prefs.getString(_lastCalibrationDateKey);
    if (dateId == null || dateId.isEmpty) return null;
    return parseDateId(dateId);
  }

  Future<void> saveAdaptiveCalibration({
    required double offsetKcal,
    required DateTime calibrationDate,
  }) async {
    final prefs = await _getPrefs();
    await prefs.setDouble(_adaptiveOffsetKey, offsetKcal);
    await prefs.setString(
      _lastCalibrationDateKey,
      formatDateId(calibrationDate),
    );
  }
}

final nutritionLocalStoreProvider = Provider<NutritionLocalStore>((ref) {
  return NutritionLocalStore();
});
