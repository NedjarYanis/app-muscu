import 'package:freezed_annotation/freezed_annotation.dart';

part 'nutrition_models.freezed.dart';
part 'nutrition_models.g.dart';

/// Four meal tabs matching `DESIGN.md` V2 & `v2_03_nutrition_scanner.png`.
enum MealCategory {
  @JsonValue('breakfast')
  breakfast,
  @JsonValue('lunch')
  lunch,
  @JsonValue('dinner')
  dinner,
  @JsonValue('snack')
  snack,
}

extension MealCategoryExt on MealCategory {
  String get key => switch (this) {
    MealCategory.breakfast => 'breakfast',
    MealCategory.lunch => 'lunch',
    MealCategory.dinner => 'dinner',
    MealCategory.snack => 'snack',
  };

  /// Compact tab label ensuring zero truncation on narrow mobile screens.
  String get tabLabelFr => switch (this) {
    MealCategory.breakfast => 'Petit-déj.',
    MealCategory.lunch => 'Déjeuner',
    MealCategory.dinner => 'Dîner',
    MealCategory.snack => 'Collation',
  };

  /// Full French display name used in headers and summary rows.
  String get fullLabelFr => switch (this) {
    MealCategory.breakfast => 'Petit-déjeuner',
    MealCategory.lunch => 'Déjeuner',
    MealCategory.dinner => 'Dîner',
    MealCategory.snack => 'Collation',
  };
}

/// Origin of a food record for caching and quota traceability.
enum FoodSource {
  @JsonValue('openfoodfacts')
  openfoodfacts,
  @JsonValue('gemini_vision')
  geminiVision,
  @JsonValue('community')
  community,
  @JsonValue('manual')
  manual,
}

extension FoodSourceExt on FoodSource {
  String get labelFr => switch (this) {
    FoodSource.openfoodfacts => 'Open Food Facts',
    FoodSource.geminiVision => 'Scan photo IA',
    FoodSource.community => 'Communauté',
    FoodSource.manual => 'Ajout manuel',
  };

  String get firestoreValue => switch (this) {
    FoodSource.openfoodfacts => 'openfoodfacts',
    FoodSource.geminiVision => 'gemini_vision',
    FoodSource.community => 'community',
    FoodSource.manual => 'manual',
  };
}

/// Reusable food item stored in local cache and `community_foods/{barcodeOrId}`.
@freezed
abstract class FoodItem with _$FoodItem {
  const FoodItem._();

  const factory FoodItem({
    required String id,
    String? barcode,
    required String name,
    String? brand,
    String? servingSizeLabel,
    @Default(100.0) double servingQuantityG,
    required double caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
    double? fiberPer100g,
    double? sugarsPer100g,
    double? saltPer100g,
    String? imageUrl,
    @Default(FoodSource.manual) FoodSource source,
    String? createdBy,
    @Default(false) bool verified,
    String? createdAt,
    String? updatedAt,
  }) = _FoodItem;

  factory FoodItem.fromJson(Map<String, Object?> json) =>
      _$FoodItemFromJson(json);

  /// Scales declared nutrition linearly by [grams] without rewriting declared
  /// kcal from `4P + 4G + 9L` (EU 1169/2011 fiber/polyol rounding compliance).
  LoggedFoodEntry toEntryForGrams(
    double grams, {
    required String entryId,
    required String loggedAt,
  }) {
    final safeGrams = grams.isFinite && grams > 0 ? grams : 100.0;
    final factor = safeGrams / 100.0;
    return LoggedFoodEntry(
      id: entryId,
      foodId: id,
      barcode: barcode,
      name: name,
      brand: brand,
      grams: double.parse(safeGrams.toStringAsFixed(1)),
      calories: double.parse((caloriesPer100g * factor).toStringAsFixed(1)),
      proteinG: double.parse((proteinPer100g * factor).toStringAsFixed(1)),
      carbsG: double.parse((carbsPer100g * factor).toStringAsFixed(1)),
      fatG: double.parse((fatPer100g * factor).toStringAsFixed(1)),
      imageUrl: imageUrl,
      source: source,
      loggedAt: loggedAt,
    );
  }
}

/// Single logged meal item inside `DailyNutritionLog.meals`.
@freezed
abstract class LoggedFoodEntry with _$LoggedFoodEntry {
  const factory LoggedFoodEntry({
    required String id,
    String? foodId,
    String? barcode,
    required String name,
    String? brand,
    required double grams,
    required double calories,
    required double proteinG,
    required double carbsG,
    required double fatG,
    String? imageUrl,
    @Default(FoodSource.manual) FoodSource source,
    required String loggedAt,
  }) = _LoggedFoodEntry;

  factory LoggedFoodEntry.fromJson(Map<String, Object?> json) =>
      _$LoggedFoodEntryFromJson(json);
}

/// Aggregated macro totals stored on `users/{uid}/nutrition_logs/{YYYY-MM-DD}`.
@freezed
abstract class MacroTotals with _$MacroTotals {
  const factory MacroTotals({
    @Default(0.0) double calories,
    @Default(0.0) double proteinG,
    @Default(0.0) double carbsG,
    @Default(0.0) double fatG,
  }) = _MacroTotals;

  factory MacroTotals.fromJson(Map<String, Object?> json) =>
      _$MacroTotalsFromJson(json);
}

/// Daily nutrition document stored at `users/{uid}/nutrition_logs/{YYYY-MM-DD}`.
@freezed
abstract class DailyNutritionLog with _$DailyNutritionLog {
  const DailyNutritionLog._();

  const factory DailyNutritionLog({
    required String dateId,
    @Default(<String, List<LoggedFoodEntry>>{
      'breakfast': <LoggedFoodEntry>[],
      'lunch': <LoggedFoodEntry>[],
      'dinner': <LoggedFoodEntry>[],
      'snack': <LoggedFoodEntry>[],
    })
    Map<String, List<LoggedFoodEntry>> meals,
    @Default(0) int waterMl,
    @Default(2500) int waterGoalMl,
    @Default(0.0) double caloriesBurned,
    @Default(MacroTotals()) MacroTotals macros,
    double? weightKg,
    @Default('partial') String logStatus,
    required String updatedAt,
  }) = _DailyNutritionLog;

  factory DailyNutritionLog.fromJson(Map<String, Object?> json) =>
      _$DailyNutritionLogFromJson(json);

  List<LoggedFoodEntry> entriesFor(MealCategory category) =>
      meals[category.key] ?? const <LoggedFoodEntry>[];

  double caloriesFor(MealCategory category) {
    var total = 0.0;
    for (final entry in entriesFor(category)) {
      total += entry.calories;
    }
    return total;
  }

  /// Returns a normalized copy with all 4 meal keys present and fresh `macros`.
  DailyNutritionLog recomputeMacros() {
    var kcal = 0.0;
    var p = 0.0;
    var c = 0.0;
    var f = 0.0;

    final normalized = <String, List<LoggedFoodEntry>>{};
    for (final cat in MealCategory.values) {
      final list = List<LoggedFoodEntry>.from(meals[cat.key] ?? const []);
      normalized[cat.key] = list;
      for (final item in list) {
        kcal += item.calories;
        p += item.proteinG;
        c += item.carbsG;
        f += item.fatG;
      }
    }

    return copyWith(
      meals: normalized,
      macros: MacroTotals(
        calories: double.parse(kcal.toStringAsFixed(1)),
        proteinG: double.parse(p.toStringAsFixed(1)),
        carbsG: double.parse(c.toStringAsFixed(1)),
        fatG: double.parse(f.toStringAsFixed(1)),
      ),
    );
  }
}

/// Formats a [DateTime] as local `YYYY-MM-DD` Firestore document ID.
String formatDateId(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Parses a `YYYY-MM-DD` date ID into a UTC calendar date.
DateTime? parseDateId(String dateId) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(dateId);
  if (match == null) return null;
  final y = int.parse(match.group(1)!);
  final m = int.parse(match.group(2)!);
  final d = int.parse(match.group(3)!);
  return DateTime.utc(y, m, d);
}
