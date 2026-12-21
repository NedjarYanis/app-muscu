// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FoodItem _$FoodItemFromJson(Map<String, dynamic> json) => _FoodItem(
  id: json['id'] as String,
  barcode: json['barcode'] as String?,
  name: json['name'] as String,
  brand: json['brand'] as String?,
  servingSizeLabel: json['servingSizeLabel'] as String?,
  servingQuantityG: (json['servingQuantityG'] as num?)?.toDouble() ?? 100.0,
  caloriesPer100g: (json['caloriesPer100g'] as num).toDouble(),
  proteinPer100g: (json['proteinPer100g'] as num).toDouble(),
  carbsPer100g: (json['carbsPer100g'] as num).toDouble(),
  fatPer100g: (json['fatPer100g'] as num).toDouble(),
  fiberPer100g: (json['fiberPer100g'] as num?)?.toDouble(),
  sugarsPer100g: (json['sugarsPer100g'] as num?)?.toDouble(),
  saltPer100g: (json['saltPer100g'] as num?)?.toDouble(),
  imageUrl: json['imageUrl'] as String?,
  source:
      $enumDecodeNullable(_$FoodSourceEnumMap, json['source']) ??
      FoodSource.manual,
  createdBy: json['createdBy'] as String?,
  verified: json['verified'] as bool? ?? false,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$FoodItemToJson(_FoodItem instance) => <String, dynamic>{
  'id': instance.id,
  'barcode': instance.barcode,
  'name': instance.name,
  'brand': instance.brand,
  'servingSizeLabel': instance.servingSizeLabel,
  'servingQuantityG': instance.servingQuantityG,
  'caloriesPer100g': instance.caloriesPer100g,
  'proteinPer100g': instance.proteinPer100g,
  'carbsPer100g': instance.carbsPer100g,
  'fatPer100g': instance.fatPer100g,
  'fiberPer100g': instance.fiberPer100g,
  'sugarsPer100g': instance.sugarsPer100g,
  'saltPer100g': instance.saltPer100g,
  'imageUrl': instance.imageUrl,
  'source': _$FoodSourceEnumMap[instance.source]!,
  'createdBy': instance.createdBy,
  'verified': instance.verified,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

const _$FoodSourceEnumMap = {
  FoodSource.openfoodfacts: 'openfoodfacts',
  FoodSource.geminiVision: 'gemini_vision',
  FoodSource.community: 'community',
  FoodSource.manual: 'manual',
};

_LoggedFoodEntry _$LoggedFoodEntryFromJson(Map<String, dynamic> json) =>
    _LoggedFoodEntry(
      id: json['id'] as String,
      foodId: json['foodId'] as String?,
      barcode: json['barcode'] as String?,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      grams: (json['grams'] as num).toDouble(),
      calories: (json['calories'] as num).toDouble(),
      proteinG: (json['proteinG'] as num).toDouble(),
      carbsG: (json['carbsG'] as num).toDouble(),
      fatG: (json['fatG'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      source:
          $enumDecodeNullable(_$FoodSourceEnumMap, json['source']) ??
          FoodSource.manual,
      loggedAt: json['loggedAt'] as String,
    );

Map<String, dynamic> _$LoggedFoodEntryToJson(_LoggedFoodEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'foodId': instance.foodId,
      'barcode': instance.barcode,
      'name': instance.name,
      'brand': instance.brand,
      'grams': instance.grams,
      'calories': instance.calories,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
      'imageUrl': instance.imageUrl,
      'source': _$FoodSourceEnumMap[instance.source]!,
      'loggedAt': instance.loggedAt,
    };

_MacroTotals _$MacroTotalsFromJson(Map<String, dynamic> json) => _MacroTotals(
  calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
  proteinG: (json['proteinG'] as num?)?.toDouble() ?? 0.0,
  carbsG: (json['carbsG'] as num?)?.toDouble() ?? 0.0,
  fatG: (json['fatG'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$MacroTotalsToJson(_MacroTotals instance) =>
    <String, dynamic>{
      'calories': instance.calories,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
    };

_DailyNutritionLog _$DailyNutritionLogFromJson(Map<String, dynamic> json) =>
    _DailyNutritionLog(
      dateId: json['dateId'] as String,
      meals:
          (json['meals'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              k,
              (e as List<dynamic>)
                  .map(
                    (e) => LoggedFoodEntry.fromJson(e as Map<String, dynamic>),
                  )
                  .toList(),
            ),
          ) ??
          const <String, List<LoggedFoodEntry>>{
            'breakfast': <LoggedFoodEntry>[],
            'lunch': <LoggedFoodEntry>[],
            'dinner': <LoggedFoodEntry>[],
            'snack': <LoggedFoodEntry>[],
          },
      waterMl: (json['waterMl'] as num?)?.toInt() ?? 0,
      waterGoalMl: (json['waterGoalMl'] as num?)?.toInt() ?? 2500,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0.0,
      macros: json['macros'] == null
          ? const MacroTotals()
          : MacroTotals.fromJson(json['macros'] as Map<String, dynamic>),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      logStatus: json['logStatus'] as String? ?? 'partial',
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$DailyNutritionLogToJson(_DailyNutritionLog instance) =>
    <String, dynamic>{
      'dateId': instance.dateId,
      'meals': instance.meals,
      'waterMl': instance.waterMl,
      'waterGoalMl': instance.waterGoalMl,
      'caloriesBurned': instance.caloriesBurned,
      'macros': instance.macros,
      'weightKg': instance.weightKg,
      'logStatus': instance.logStatus,
      'updatedAt': instance.updatedAt,
    };
