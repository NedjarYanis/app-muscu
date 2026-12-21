import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../domain/nutrition_models.dart';

/// HTTP client for Open Food Facts (free, anonymous-safe endpoints).
///
/// Verified during Phase 2 dev:
/// - Barcode lookup uses `world.openfoodfacts.org/api/v2/product/{code}.json`.
/// - Keyword search uses `search.openfoodfacts.org/search` (Search-a-licious),
///   because legacy `world.openfoodfacts.org/api/v2/search` and `cgi/search.pl`
///   are gated behind Open Food Facts login walls.
class OpenFoodFactsClient {
  OpenFoodFactsClient({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const Map<String, String> _defaultHeaders = {
    'User-Agent': 'AppMuscu/1.0 (+https://appmuscu.local)',
    'Accept': 'application/json',
  };

  static const String _productFields =
      'code,product_name,product_name_fr,generic_name_fr,brands,quantity,'
      'serving_size,serving_quantity,image_front_small_url,nutriments';

  static const String _searchFields =
      'code,product_name,brands,nutriments,serving_size,serving_quantity,'
      'image_front_small_url';

  final http.Client _client;
  final bool _ownsClient;

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Cleans a scanned or typed barcode to safe alphanumeric characters.
  static String sanitizeBarcode(String raw) {
    return raw.trim().replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
  }

  /// Fetches a single product by barcode from Open Food Facts v2 API.
  Future<FoodItem?> fetchByBarcode(String rawBarcode) async {
    final barcode = sanitizeBarcode(rawBarcode);
    if (barcode.length < 4 || barcode.length > 64) return null;

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': _productFields},
    );

    final response = await _client
        .get(uri, headers: _defaultHeaders)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 404) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['status'] != 1) return null;

    final product = decoded['product'];
    if (product is! Map<String, dynamic>) return null;

    return parseProductJson(product, fallbackBarcode: barcode);
  }

  /// Searches French food products via Search-a-licious (`search.openfoodfacts.org`).
  Future<List<FoodItem>> searchProducts(
    String query, {
    int pageSize = 12,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = Uri.https('search.openfoodfacts.org', '/search', {
      'q': trimmed,
      'langs': 'fr',
      'page_size': pageSize.clamp(1, 30).toString(),
      'fields': _searchFields,
    });

    final response = await _client
        .get(uri, headers: _defaultHeaders)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return const [];
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return const [];

    final hits = decoded['hits'];
    if (hits is! List) return const [];

    final results = <FoodItem>[];
    for (final rawHit in hits) {
      if (rawHit is Map) {
        final parsed = parseProductJson(Map<String, dynamic>.from(rawHit));
        if (parsed != null) results.add(parsed);
      }
    }
    return results;
  }

  /// Parses an Open Food Facts v2 or Search-a-licious product map safely.
  ///
  /// Handles real-world French product edge cases:
  /// - `product_name_fr` -> `product_name` -> `generic_name_fr` fallback chain
  /// - `brands` as `String` or `List`
  /// - `serving_quantity` as `num` or numeric `String` (default `100.0`)
  /// - `energy-kcal_100g` -> `energy-kcal_value` -> `energy-kj_100g / 4.184`
  ///   -> `4P + 4G + 9L` ONLY when energy is completely missing
  /// - Negative / NaN / infinite values clamped to `0.0`
  static FoodItem? parseProductJson(
    Map<String, dynamic> raw, {
    String? fallbackBarcode,
  }) {
    final code = sanitizeBarcode(
      (raw['code']?.toString() ?? fallbackBarcode ?? ''),
    );
    final name = _firstNonEmpty([
      raw['product_name_fr']?.toString(),
      raw['product_name']?.toString(),
      raw['generic_name_fr']?.toString(),
    ]);
    final brand = _parseBrand(raw['brands']);
    final nutrimentsRaw = raw['nutriments'];
    final nutriments = nutrimentsRaw is Map
        ? Map<String, dynamic>.from(nutrimentsRaw)
        : const <String, dynamic>{};

    final proteins = _readNutrient(nutriments, 'proteins_100g', max: 100.0);
    final carbs = _readNutrient(nutriments, 'carbohydrates_100g', max: 100.0);
    final fat = _readNutrient(nutriments, 'fat_100g', max: 100.0);

    var kcal = _readOptionalNutrient(
      nutriments,
      'energy-kcal_100g',
      max: 950.0,
    );
    kcal ??= _readOptionalNutrient(nutriments, 'energy-kcal_value', max: 950.0);
    if (kcal == null) {
      final kj =
          _readOptionalNutrient(nutriments, 'energy-kj_100g', max: 4000.0) ??
          _readOptionalNutrient(nutriments, 'energy_100g', max: 4000.0);
      if (kj != null) {
        kcal = (kj / 4.184).clamp(0.0, 950.0).toDouble();
      } else if (proteins > 0 || carbs > 0 || fat > 0) {
        kcal = ((4 * proteins) + (4 * carbs) + (9 * fat))
            .clamp(0.0, 950.0)
            .toDouble();
      } else {
        kcal = 0.0;
      }
    }

    if (name == null && kcal == 0 && proteins == 0 && carbs == 0 && fat == 0) {
      return null;
    }

    final servingG = _parseServingQuantity(raw['serving_quantity']);
    final servingLabel = _firstNonEmpty([
      raw['serving_size']?.toString(),
      raw['quantity']?.toString(),
    ]);
    final imageUrl = _firstNonEmpty([raw['image_front_small_url']?.toString()]);

    final now = DateTime.now().toIso8601String();
    final safeId = code.isNotEmpty
        ? code
        : 'off_${(name ?? 'produit').hashCode.abs()}';

    return FoodItem(
      id: safeId,
      barcode: code.isNotEmpty ? code : null,
      name: name ?? 'Produit $code',
      brand: brand,
      servingSizeLabel: servingLabel,
      servingQuantityG: servingG,
      caloriesPer100g: double.parse(kcal.toStringAsFixed(1)),
      proteinPer100g: double.parse(proteins.toStringAsFixed(1)),
      carbsPer100g: double.parse(carbs.toStringAsFixed(1)),
      fatPer100g: double.parse(fat.toStringAsFixed(1)),
      fiberPer100g: _readOptionalNutrient(nutriments, 'fiber_100g', max: 100.0),
      sugarsPer100g: _readOptionalNutrient(
        nutriments,
        'sugars_100g',
        max: 100.0,
      ),
      saltPer100g: _readOptionalNutrient(nutriments, 'salt_100g', max: 100.0),
      imageUrl: imageUrl,
      source: FoodSource.openfoodfacts,
      verified: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) {
        return v.trim();
      }
    }
    return null;
  }

  static String? _parseBrand(Object? raw) {
    if (raw is String) {
      final trimmed = raw.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    if (raw is List) {
      final joined = raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .take(2)
          .join(', ');
      return joined.isEmpty ? null : joined;
    }
    return null;
  }

  static double _parseServingQuantity(Object? raw) {
    final parsed = _toDouble(raw);
    if (parsed == null || !parsed.isFinite || parsed <= 0 || parsed > 5000) {
      return 100.0;
    }
    return double.parse(parsed.toStringAsFixed(1));
  }

  static double _readNutrient(
    Map<String, dynamic> nutriments,
    String key, {
    required double max,
  }) {
    return _readOptionalNutrient(nutriments, key, max: max) ?? 0.0;
  }

  static double? _readOptionalNutrient(
    Map<String, dynamic> nutriments,
    String key, {
    required double max,
  }) {
    final val = _toDouble(nutriments[key]);
    if (val == null || !val.isFinite) return null;
    if (val < 0) return 0.0;
    return double.parse(val.clamp(0.0, max).toDouble().toStringAsFixed(1));
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final normalized = value.trim().replaceAll(',', '.');
      return double.tryParse(normalized);
    }
    return null;
  }
}

final openFoodFactsClientProvider = Provider<OpenFoodFactsClient>((ref) {
  final client = OpenFoodFactsClient();
  ref.onDispose(client.dispose);
  return client;
});
