// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FoodItem {

 String get id; String? get barcode; String get name; String? get brand; String? get servingSizeLabel; double get servingQuantityG; double get caloriesPer100g; double get proteinPer100g; double get carbsPer100g; double get fatPer100g; double? get fiberPer100g; double? get sugarsPer100g; double? get saltPer100g; String? get imageUrl; FoodSource get source; String? get createdBy; bool get verified; String? get createdAt; String? get updatedAt;
/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodItemCopyWith<FoodItem> get copyWith => _$FoodItemCopyWithImpl<FoodItem>(this as FoodItem, _$identity);

  /// Serializes this FoodItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FoodItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FoodItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.servingSizeLabel, _this.servingSizeLabel) || other.servingSizeLabel == _this.servingSizeLabel)&&(identical(other.servingQuantityG, _this.servingQuantityG) || other.servingQuantityG == _this.servingQuantityG)&&(identical(other.caloriesPer100g, _this.caloriesPer100g) || other.caloriesPer100g == _this.caloriesPer100g)&&(identical(other.proteinPer100g, _this.proteinPer100g) || other.proteinPer100g == _this.proteinPer100g)&&(identical(other.carbsPer100g, _this.carbsPer100g) || other.carbsPer100g == _this.carbsPer100g)&&(identical(other.fatPer100g, _this.fatPer100g) || other.fatPer100g == _this.fatPer100g)&&(identical(other.fiberPer100g, _this.fiberPer100g) || other.fiberPer100g == _this.fiberPer100g)&&(identical(other.sugarsPer100g, _this.sugarsPer100g) || other.sugarsPer100g == _this.sugarsPer100g)&&(identical(other.saltPer100g, _this.saltPer100g) || other.saltPer100g == _this.saltPer100g)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FoodItem;
  return Object.hashAll([runtimeType,_this.id,_this.barcode,_this.name,_this.brand,_this.servingSizeLabel,_this.servingQuantityG,_this.caloriesPer100g,_this.proteinPer100g,_this.carbsPer100g,_this.fatPer100g,_this.fiberPer100g,_this.sugarsPer100g,_this.saltPer100g,_this.imageUrl,_this.source,_this.createdBy,_this.verified,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as FoodItem;
  return 'FoodItem(id: ${_this.id}, barcode: ${_this.barcode}, name: ${_this.name}, brand: ${_this.brand}, servingSizeLabel: ${_this.servingSizeLabel}, servingQuantityG: ${_this.servingQuantityG}, caloriesPer100g: ${_this.caloriesPer100g}, proteinPer100g: ${_this.proteinPer100g}, carbsPer100g: ${_this.carbsPer100g}, fatPer100g: ${_this.fatPer100g}, fiberPer100g: ${_this.fiberPer100g}, sugarsPer100g: ${_this.sugarsPer100g}, saltPer100g: ${_this.saltPer100g}, imageUrl: ${_this.imageUrl}, source: ${_this.source}, createdBy: ${_this.createdBy}, verified: ${_this.verified}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $FoodItemCopyWith<$Res>  {
  factory $FoodItemCopyWith(FoodItem value, $Res Function(FoodItem) _then) = _$FoodItemCopyWithImpl;
@useResult
$Res call({
 String id, String? barcode, String name, String? brand, String? servingSizeLabel, double servingQuantityG, double caloriesPer100g, double proteinPer100g, double carbsPer100g, double fatPer100g, double? fiberPer100g, double? sugarsPer100g, double? saltPer100g, String? imageUrl, FoodSource source, String? createdBy, bool verified, String? createdAt, String? updatedAt
});




}
/// @nodoc
class _$FoodItemCopyWithImpl<$Res>
    implements $FoodItemCopyWith<$Res> {
  _$FoodItemCopyWithImpl(this._self, this._then);

  final FoodItem _self;
  final $Res Function(FoodItem) _then;

/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? barcode = freezed,Object? name = null,Object? brand = freezed,Object? servingSizeLabel = freezed,Object? servingQuantityG = null,Object? caloriesPer100g = null,Object? proteinPer100g = null,Object? carbsPer100g = null,Object? fatPer100g = null,Object? fiberPer100g = freezed,Object? sugarsPer100g = freezed,Object? saltPer100g = freezed,Object? imageUrl = freezed,Object? source = null,Object? createdBy = freezed,Object? verified = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(FoodItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,servingSizeLabel: freezed == servingSizeLabel ? _self.servingSizeLabel : servingSizeLabel // ignore: cast_nullable_to_non_nullable
as String?,servingQuantityG: null == servingQuantityG ? _self.servingQuantityG : servingQuantityG // ignore: cast_nullable_to_non_nullable
as double,caloriesPer100g: null == caloriesPer100g ? _self.caloriesPer100g : caloriesPer100g // ignore: cast_nullable_to_non_nullable
as double,proteinPer100g: null == proteinPer100g ? _self.proteinPer100g : proteinPer100g // ignore: cast_nullable_to_non_nullable
as double,carbsPer100g: null == carbsPer100g ? _self.carbsPer100g : carbsPer100g // ignore: cast_nullable_to_non_nullable
as double,fatPer100g: null == fatPer100g ? _self.fatPer100g : fatPer100g // ignore: cast_nullable_to_non_nullable
as double,fiberPer100g: freezed == fiberPer100g ? _self.fiberPer100g : fiberPer100g // ignore: cast_nullable_to_non_nullable
as double?,sugarsPer100g: freezed == sugarsPer100g ? _self.sugarsPer100g : sugarsPer100g // ignore: cast_nullable_to_non_nullable
as double?,saltPer100g: freezed == saltPer100g ? _self.saltPer100g : saltPer100g // ignore: cast_nullable_to_non_nullable
as double?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FoodSource,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FoodItem].
extension FoodItemPatterns on FoodItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FoodItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FoodItem value)  $default,){
final _that = this;
switch (_that) {
case _FoodItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FoodItem value)?  $default,){
final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? barcode,  String name,  String? brand,  String? servingSizeLabel,  double servingQuantityG,  double caloriesPer100g,  double proteinPer100g,  double carbsPer100g,  double fatPer100g,  double? fiberPer100g,  double? sugarsPer100g,  double? saltPer100g,  String? imageUrl,  FoodSource source,  String? createdBy,  bool verified,  String? createdAt,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
return $default(_that.id,_that.barcode,_that.name,_that.brand,_that.servingSizeLabel,_that.servingQuantityG,_that.caloriesPer100g,_that.proteinPer100g,_that.carbsPer100g,_that.fatPer100g,_that.fiberPer100g,_that.sugarsPer100g,_that.saltPer100g,_that.imageUrl,_that.source,_that.createdBy,_that.verified,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? barcode,  String name,  String? brand,  String? servingSizeLabel,  double servingQuantityG,  double caloriesPer100g,  double proteinPer100g,  double carbsPer100g,  double fatPer100g,  double? fiberPer100g,  double? sugarsPer100g,  double? saltPer100g,  String? imageUrl,  FoodSource source,  String? createdBy,  bool verified,  String? createdAt,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _FoodItem():
return $default(_that.id,_that.barcode,_that.name,_that.brand,_that.servingSizeLabel,_that.servingQuantityG,_that.caloriesPer100g,_that.proteinPer100g,_that.carbsPer100g,_that.fatPer100g,_that.fiberPer100g,_that.sugarsPer100g,_that.saltPer100g,_that.imageUrl,_that.source,_that.createdBy,_that.verified,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? barcode,  String name,  String? brand,  String? servingSizeLabel,  double servingQuantityG,  double caloriesPer100g,  double proteinPer100g,  double carbsPer100g,  double fatPer100g,  double? fiberPer100g,  double? sugarsPer100g,  double? saltPer100g,  String? imageUrl,  FoodSource source,  String? createdBy,  bool verified,  String? createdAt,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _FoodItem() when $default != null:
return $default(_that.id,_that.barcode,_that.name,_that.brand,_that.servingSizeLabel,_that.servingQuantityG,_that.caloriesPer100g,_that.proteinPer100g,_that.carbsPer100g,_that.fatPer100g,_that.fiberPer100g,_that.sugarsPer100g,_that.saltPer100g,_that.imageUrl,_that.source,_that.createdBy,_that.verified,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FoodItem extends FoodItem {
  const _FoodItem({required this.id, this.barcode, required this.name, this.brand, this.servingSizeLabel, this.servingQuantityG = 100.0, required this.caloriesPer100g, required this.proteinPer100g, required this.carbsPer100g, required this.fatPer100g, this.fiberPer100g, this.sugarsPer100g, this.saltPer100g, this.imageUrl, this.source = FoodSource.manual, this.createdBy, this.verified = false, this.createdAt, this.updatedAt}): super._();
  factory _FoodItem.fromJson(Map<String, dynamic> json) => _$FoodItemFromJson(json);

@override final  String id;
@override final  String? barcode;
@override final  String name;
@override final  String? brand;
@override final  String? servingSizeLabel;
@override@JsonKey() final  double servingQuantityG;
@override final  double caloriesPer100g;
@override final  double proteinPer100g;
@override final  double carbsPer100g;
@override final  double fatPer100g;
@override final  double? fiberPer100g;
@override final  double? sugarsPer100g;
@override final  double? saltPer100g;
@override final  String? imageUrl;
@override@JsonKey() final  FoodSource source;
@override final  String? createdBy;
@override@JsonKey() final  bool verified;
@override final  String? createdAt;
@override final  String? updatedAt;

/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodItemCopyWith<_FoodItem> get copyWith => __$FoodItemCopyWithImpl<_FoodItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FoodItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FoodItem&&(identical(other.id, id) || other.id == id)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.name, name) || other.name == name)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.servingSizeLabel, servingSizeLabel) || other.servingSizeLabel == servingSizeLabel)&&(identical(other.servingQuantityG, servingQuantityG) || other.servingQuantityG == servingQuantityG)&&(identical(other.caloriesPer100g, caloriesPer100g) || other.caloriesPer100g == caloriesPer100g)&&(identical(other.proteinPer100g, proteinPer100g) || other.proteinPer100g == proteinPer100g)&&(identical(other.carbsPer100g, carbsPer100g) || other.carbsPer100g == carbsPer100g)&&(identical(other.fatPer100g, fatPer100g) || other.fatPer100g == fatPer100g)&&(identical(other.fiberPer100g, fiberPer100g) || other.fiberPer100g == fiberPer100g)&&(identical(other.sugarsPer100g, sugarsPer100g) || other.sugarsPer100g == sugarsPer100g)&&(identical(other.saltPer100g, saltPer100g) || other.saltPer100g == saltPer100g)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.source, source) || other.source == source)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,barcode,name,brand,servingSizeLabel,servingQuantityG,caloriesPer100g,proteinPer100g,carbsPer100g,fatPer100g,fiberPer100g,sugarsPer100g,saltPer100g,imageUrl,source,createdBy,verified,createdAt,updatedAt]);
}

@override
String toString() {
    return 'FoodItem(id: $id, barcode: $barcode, name: $name, brand: $brand, servingSizeLabel: $servingSizeLabel, servingQuantityG: $servingQuantityG, caloriesPer100g: $caloriesPer100g, proteinPer100g: $proteinPer100g, carbsPer100g: $carbsPer100g, fatPer100g: $fatPer100g, fiberPer100g: $fiberPer100g, sugarsPer100g: $sugarsPer100g, saltPer100g: $saltPer100g, imageUrl: $imageUrl, source: $source, createdBy: $createdBy, verified: $verified, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$FoodItemCopyWith<$Res> implements $FoodItemCopyWith<$Res> {
  factory _$FoodItemCopyWith(_FoodItem value, $Res Function(_FoodItem) _then) = __$FoodItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String? barcode, String name, String? brand, String? servingSizeLabel, double servingQuantityG, double caloriesPer100g, double proteinPer100g, double carbsPer100g, double fatPer100g, double? fiberPer100g, double? sugarsPer100g, double? saltPer100g, String? imageUrl, FoodSource source, String? createdBy, bool verified, String? createdAt, String? updatedAt
});




}
/// @nodoc
class __$FoodItemCopyWithImpl<$Res>
    implements _$FoodItemCopyWith<$Res> {
  __$FoodItemCopyWithImpl(this._self, this._then);

  final _FoodItem _self;
  final $Res Function(_FoodItem) _then;

/// Create a copy of FoodItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? barcode = freezed,Object? name = null,Object? brand = freezed,Object? servingSizeLabel = freezed,Object? servingQuantityG = null,Object? caloriesPer100g = null,Object? proteinPer100g = null,Object? carbsPer100g = null,Object? fatPer100g = null,Object? fiberPer100g = freezed,Object? sugarsPer100g = freezed,Object? saltPer100g = freezed,Object? imageUrl = freezed,Object? source = null,Object? createdBy = freezed,Object? verified = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_FoodItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,servingSizeLabel: freezed == servingSizeLabel ? _self.servingSizeLabel : servingSizeLabel // ignore: cast_nullable_to_non_nullable
as String?,servingQuantityG: null == servingQuantityG ? _self.servingQuantityG : servingQuantityG // ignore: cast_nullable_to_non_nullable
as double,caloriesPer100g: null == caloriesPer100g ? _self.caloriesPer100g : caloriesPer100g // ignore: cast_nullable_to_non_nullable
as double,proteinPer100g: null == proteinPer100g ? _self.proteinPer100g : proteinPer100g // ignore: cast_nullable_to_non_nullable
as double,carbsPer100g: null == carbsPer100g ? _self.carbsPer100g : carbsPer100g // ignore: cast_nullable_to_non_nullable
as double,fatPer100g: null == fatPer100g ? _self.fatPer100g : fatPer100g // ignore: cast_nullable_to_non_nullable
as double,fiberPer100g: freezed == fiberPer100g ? _self.fiberPer100g : fiberPer100g // ignore: cast_nullable_to_non_nullable
as double?,sugarsPer100g: freezed == sugarsPer100g ? _self.sugarsPer100g : sugarsPer100g // ignore: cast_nullable_to_non_nullable
as double?,saltPer100g: freezed == saltPer100g ? _self.saltPer100g : saltPer100g // ignore: cast_nullable_to_non_nullable
as double?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FoodSource,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LoggedFoodEntry {

 String get id; String? get foodId; String? get barcode; String get name; String? get brand; double get grams; double get calories; double get proteinG; double get carbsG; double get fatG; String? get imageUrl; FoodSource get source; String get loggedAt;
/// Create a copy of LoggedFoodEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoggedFoodEntryCopyWith<LoggedFoodEntry> get copyWith => _$LoggedFoodEntryCopyWithImpl<LoggedFoodEntry>(this as LoggedFoodEntry, _$identity);

  /// Serializes this LoggedFoodEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LoggedFoodEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoggedFoodEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.grams, _this.grams) || other.grams == _this.grams)&&(identical(other.calories, _this.calories) || other.calories == _this.calories)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.loggedAt, _this.loggedAt) || other.loggedAt == _this.loggedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LoggedFoodEntry;
  return Object.hash(runtimeType,_this.id,_this.foodId,_this.barcode,_this.name,_this.brand,_this.grams,_this.calories,_this.proteinG,_this.carbsG,_this.fatG,_this.imageUrl,_this.source,_this.loggedAt);
}

@override
String toString() {
  final _this = this as LoggedFoodEntry;
  return 'LoggedFoodEntry(id: ${_this.id}, foodId: ${_this.foodId}, barcode: ${_this.barcode}, name: ${_this.name}, brand: ${_this.brand}, grams: ${_this.grams}, calories: ${_this.calories}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG}, imageUrl: ${_this.imageUrl}, source: ${_this.source}, loggedAt: ${_this.loggedAt})';
}


}

/// @nodoc
abstract mixin class $LoggedFoodEntryCopyWith<$Res>  {
  factory $LoggedFoodEntryCopyWith(LoggedFoodEntry value, $Res Function(LoggedFoodEntry) _then) = _$LoggedFoodEntryCopyWithImpl;
@useResult
$Res call({
 String id, String? foodId, String? barcode, String name, String? brand, double grams, double calories, double proteinG, double carbsG, double fatG, String? imageUrl, FoodSource source, String loggedAt
});




}
/// @nodoc
class _$LoggedFoodEntryCopyWithImpl<$Res>
    implements $LoggedFoodEntryCopyWith<$Res> {
  _$LoggedFoodEntryCopyWithImpl(this._self, this._then);

  final LoggedFoodEntry _self;
  final $Res Function(LoggedFoodEntry) _then;

/// Create a copy of LoggedFoodEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? foodId = freezed,Object? barcode = freezed,Object? name = null,Object? brand = freezed,Object? grams = null,Object? calories = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? imageUrl = freezed,Object? source = null,Object? loggedAt = null,}) {
  return _then(LoggedFoodEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,grams: null == grams ? _self.grams : grams // ignore: cast_nullable_to_non_nullable
as double,calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FoodSource,loggedAt: null == loggedAt ? _self.loggedAt : loggedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LoggedFoodEntry].
extension LoggedFoodEntryPatterns on LoggedFoodEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoggedFoodEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoggedFoodEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoggedFoodEntry value)  $default,){
final _that = this;
switch (_that) {
case _LoggedFoodEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoggedFoodEntry value)?  $default,){
final _that = this;
switch (_that) {
case _LoggedFoodEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? foodId,  String? barcode,  String name,  String? brand,  double grams,  double calories,  double proteinG,  double carbsG,  double fatG,  String? imageUrl,  FoodSource source,  String loggedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoggedFoodEntry() when $default != null:
return $default(_that.id,_that.foodId,_that.barcode,_that.name,_that.brand,_that.grams,_that.calories,_that.proteinG,_that.carbsG,_that.fatG,_that.imageUrl,_that.source,_that.loggedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? foodId,  String? barcode,  String name,  String? brand,  double grams,  double calories,  double proteinG,  double carbsG,  double fatG,  String? imageUrl,  FoodSource source,  String loggedAt)  $default,) {final _that = this;
switch (_that) {
case _LoggedFoodEntry():
return $default(_that.id,_that.foodId,_that.barcode,_that.name,_that.brand,_that.grams,_that.calories,_that.proteinG,_that.carbsG,_that.fatG,_that.imageUrl,_that.source,_that.loggedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? foodId,  String? barcode,  String name,  String? brand,  double grams,  double calories,  double proteinG,  double carbsG,  double fatG,  String? imageUrl,  FoodSource source,  String loggedAt)?  $default,) {final _that = this;
switch (_that) {
case _LoggedFoodEntry() when $default != null:
return $default(_that.id,_that.foodId,_that.barcode,_that.name,_that.brand,_that.grams,_that.calories,_that.proteinG,_that.carbsG,_that.fatG,_that.imageUrl,_that.source,_that.loggedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LoggedFoodEntry implements LoggedFoodEntry {
  const _LoggedFoodEntry({required this.id, this.foodId, this.barcode, required this.name, this.brand, required this.grams, required this.calories, required this.proteinG, required this.carbsG, required this.fatG, this.imageUrl, this.source = FoodSource.manual, required this.loggedAt});
  factory _LoggedFoodEntry.fromJson(Map<String, dynamic> json) => _$LoggedFoodEntryFromJson(json);

@override final  String id;
@override final  String? foodId;
@override final  String? barcode;
@override final  String name;
@override final  String? brand;
@override final  double grams;
@override final  double calories;
@override final  double proteinG;
@override final  double carbsG;
@override final  double fatG;
@override final  String? imageUrl;
@override@JsonKey() final  FoodSource source;
@override final  String loggedAt;

/// Create a copy of LoggedFoodEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoggedFoodEntryCopyWith<_LoggedFoodEntry> get copyWith => __$LoggedFoodEntryCopyWithImpl<_LoggedFoodEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoggedFoodEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoggedFoodEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.name, name) || other.name == name)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.grams, grams) || other.grams == grams)&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.source, source) || other.source == source)&&(identical(other.loggedAt, loggedAt) || other.loggedAt == loggedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,foodId,barcode,name,brand,grams,calories,proteinG,carbsG,fatG,imageUrl,source,loggedAt);
}

@override
String toString() {
    return 'LoggedFoodEntry(id: $id, foodId: $foodId, barcode: $barcode, name: $name, brand: $brand, grams: $grams, calories: $calories, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG, imageUrl: $imageUrl, source: $source, loggedAt: $loggedAt)';
}


}

/// @nodoc
abstract mixin class _$LoggedFoodEntryCopyWith<$Res> implements $LoggedFoodEntryCopyWith<$Res> {
  factory _$LoggedFoodEntryCopyWith(_LoggedFoodEntry value, $Res Function(_LoggedFoodEntry) _then) = __$LoggedFoodEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String? foodId, String? barcode, String name, String? brand, double grams, double calories, double proteinG, double carbsG, double fatG, String? imageUrl, FoodSource source, String loggedAt
});




}
/// @nodoc
class __$LoggedFoodEntryCopyWithImpl<$Res>
    implements _$LoggedFoodEntryCopyWith<$Res> {
  __$LoggedFoodEntryCopyWithImpl(this._self, this._then);

  final _LoggedFoodEntry _self;
  final $Res Function(_LoggedFoodEntry) _then;

/// Create a copy of LoggedFoodEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? foodId = freezed,Object? barcode = freezed,Object? name = null,Object? brand = freezed,Object? grams = null,Object? calories = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? imageUrl = freezed,Object? source = null,Object? loggedAt = null,}) {
  return _then(_LoggedFoodEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,grams: null == grams ? _self.grams : grams // ignore: cast_nullable_to_non_nullable
as double,calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FoodSource,loggedAt: null == loggedAt ? _self.loggedAt : loggedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MacroTotals {

 double get calories; double get proteinG; double get carbsG; double get fatG;
/// Create a copy of MacroTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MacroTotalsCopyWith<MacroTotals> get copyWith => _$MacroTotalsCopyWithImpl<MacroTotals>(this as MacroTotals, _$identity);

  /// Serializes this MacroTotals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MacroTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MacroTotals&&(identical(other.calories, _this.calories) || other.calories == _this.calories)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MacroTotals;
  return Object.hash(runtimeType,_this.calories,_this.proteinG,_this.carbsG,_this.fatG);
}

@override
String toString() {
  final _this = this as MacroTotals;
  return 'MacroTotals(calories: ${_this.calories}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG})';
}


}

/// @nodoc
abstract mixin class $MacroTotalsCopyWith<$Res>  {
  factory $MacroTotalsCopyWith(MacroTotals value, $Res Function(MacroTotals) _then) = _$MacroTotalsCopyWithImpl;
@useResult
$Res call({
 double calories, double proteinG, double carbsG, double fatG
});




}
/// @nodoc
class _$MacroTotalsCopyWithImpl<$Res>
    implements $MacroTotalsCopyWith<$Res> {
  _$MacroTotalsCopyWithImpl(this._self, this._then);

  final MacroTotals _self;
  final $Res Function(MacroTotals) _then;

/// Create a copy of MacroTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? calories = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(MacroTotals(
calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MacroTotals].
extension MacroTotalsPatterns on MacroTotals {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MacroTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MacroTotals() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MacroTotals value)  $default,){
final _that = this;
switch (_that) {
case _MacroTotals():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MacroTotals value)?  $default,){
final _that = this;
switch (_that) {
case _MacroTotals() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double calories,  double proteinG,  double carbsG,  double fatG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MacroTotals() when $default != null:
return $default(_that.calories,_that.proteinG,_that.carbsG,_that.fatG);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double calories,  double proteinG,  double carbsG,  double fatG)  $default,) {final _that = this;
switch (_that) {
case _MacroTotals():
return $default(_that.calories,_that.proteinG,_that.carbsG,_that.fatG);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double calories,  double proteinG,  double carbsG,  double fatG)?  $default,) {final _that = this;
switch (_that) {
case _MacroTotals() when $default != null:
return $default(_that.calories,_that.proteinG,_that.carbsG,_that.fatG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MacroTotals implements MacroTotals {
  const _MacroTotals({this.calories = 0.0, this.proteinG = 0.0, this.carbsG = 0.0, this.fatG = 0.0});
  factory _MacroTotals.fromJson(Map<String, dynamic> json) => _$MacroTotalsFromJson(json);

@override@JsonKey() final  double calories;
@override@JsonKey() final  double proteinG;
@override@JsonKey() final  double carbsG;
@override@JsonKey() final  double fatG;

/// Create a copy of MacroTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MacroTotalsCopyWith<_MacroTotals> get copyWith => __$MacroTotalsCopyWithImpl<_MacroTotals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MacroTotalsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MacroTotals&&(identical(other.calories, calories) || other.calories == calories)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,calories,proteinG,carbsG,fatG);
}

@override
String toString() {
    return 'MacroTotals(calories: $calories, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG)';
}


}

/// @nodoc
abstract mixin class _$MacroTotalsCopyWith<$Res> implements $MacroTotalsCopyWith<$Res> {
  factory _$MacroTotalsCopyWith(_MacroTotals value, $Res Function(_MacroTotals) _then) = __$MacroTotalsCopyWithImpl;
@override @useResult
$Res call({
 double calories, double proteinG, double carbsG, double fatG
});




}
/// @nodoc
class __$MacroTotalsCopyWithImpl<$Res>
    implements _$MacroTotalsCopyWith<$Res> {
  __$MacroTotalsCopyWithImpl(this._self, this._then);

  final _MacroTotals _self;
  final $Res Function(_MacroTotals) _then;

/// Create a copy of MacroTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? calories = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(_MacroTotals(
calories: null == calories ? _self.calories : calories // ignore: cast_nullable_to_non_nullable
as double,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as double,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as double,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$DailyNutritionLog {

 String get dateId; Map<String, List<LoggedFoodEntry>> get meals; int get waterMl; int get waterGoalMl; double get caloriesBurned; MacroTotals get macros; double? get weightKg; String get logStatus; String get updatedAt;
/// Create a copy of DailyNutritionLog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyNutritionLogCopyWith<DailyNutritionLog> get copyWith => _$DailyNutritionLogCopyWithImpl<DailyNutritionLog>(this as DailyNutritionLog, _$identity);

  /// Serializes this DailyNutritionLog to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyNutritionLog;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyNutritionLog&&(identical(other.dateId, _this.dateId) || other.dateId == _this.dateId)&&const DeepCollectionEquality().equals(other.meals, _this.meals)&&(identical(other.waterMl, _this.waterMl) || other.waterMl == _this.waterMl)&&(identical(other.waterGoalMl, _this.waterGoalMl) || other.waterGoalMl == _this.waterGoalMl)&&(identical(other.caloriesBurned, _this.caloriesBurned) || other.caloriesBurned == _this.caloriesBurned)&&(identical(other.macros, _this.macros) || other.macros == _this.macros)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.logStatus, _this.logStatus) || other.logStatus == _this.logStatus)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyNutritionLog;
  return Object.hash(runtimeType,_this.dateId,const DeepCollectionEquality().hash(_this.meals),_this.waterMl,_this.waterGoalMl,_this.caloriesBurned,_this.macros,_this.weightKg,_this.logStatus,_this.updatedAt);
}

@override
String toString() {
  final _this = this as DailyNutritionLog;
  return 'DailyNutritionLog(dateId: ${_this.dateId}, meals: ${_this.meals}, waterMl: ${_this.waterMl}, waterGoalMl: ${_this.waterGoalMl}, caloriesBurned: ${_this.caloriesBurned}, macros: ${_this.macros}, weightKg: ${_this.weightKg}, logStatus: ${_this.logStatus}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DailyNutritionLogCopyWith<$Res>  {
  factory $DailyNutritionLogCopyWith(DailyNutritionLog value, $Res Function(DailyNutritionLog) _then) = _$DailyNutritionLogCopyWithImpl;
@useResult
$Res call({
 String dateId, Map<String, List<LoggedFoodEntry>> meals, int waterMl, int waterGoalMl, double caloriesBurned, MacroTotals macros, double? weightKg, String logStatus, String updatedAt
});


$MacroTotalsCopyWith<$Res> get macros;

}
/// @nodoc
class _$DailyNutritionLogCopyWithImpl<$Res>
    implements $DailyNutritionLogCopyWith<$Res> {
  _$DailyNutritionLogCopyWithImpl(this._self, this._then);

  final DailyNutritionLog _self;
  final $Res Function(DailyNutritionLog) _then;

/// Create a copy of DailyNutritionLog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dateId = null,Object? meals = null,Object? waterMl = null,Object? waterGoalMl = null,Object? caloriesBurned = null,Object? macros = null,Object? weightKg = freezed,Object? logStatus = null,Object? updatedAt = null,}) {
  return _then(DailyNutritionLog(
dateId: null == dateId ? _self.dateId : dateId // ignore: cast_nullable_to_non_nullable
as String,meals: null == meals ? _self.meals : meals // ignore: cast_nullable_to_non_nullable
as Map<String, List<LoggedFoodEntry>>,waterMl: null == waterMl ? _self.waterMl : waterMl // ignore: cast_nullable_to_non_nullable
as int,waterGoalMl: null == waterGoalMl ? _self.waterGoalMl : waterGoalMl // ignore: cast_nullable_to_non_nullable
as int,caloriesBurned: null == caloriesBurned ? _self.caloriesBurned : caloriesBurned // ignore: cast_nullable_to_non_nullable
as double,macros: null == macros ? _self.macros : macros // ignore: cast_nullable_to_non_nullable
as MacroTotals,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,logStatus: null == logStatus ? _self.logStatus : logStatus // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of DailyNutritionLog
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MacroTotalsCopyWith<$Res> get macros {
  
  return $MacroTotalsCopyWith<$Res>(_self.macros, (value) {
    return _then(_self.copyWith(macros: value));
  });
}
}


/// Adds pattern-matching-related methods to [DailyNutritionLog].
extension DailyNutritionLogPatterns on DailyNutritionLog {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyNutritionLog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyNutritionLog() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyNutritionLog value)  $default,){
final _that = this;
switch (_that) {
case _DailyNutritionLog():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyNutritionLog value)?  $default,){
final _that = this;
switch (_that) {
case _DailyNutritionLog() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dateId,  Map<String, List<LoggedFoodEntry>> meals,  int waterMl,  int waterGoalMl,  double caloriesBurned,  MacroTotals macros,  double? weightKg,  String logStatus,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyNutritionLog() when $default != null:
return $default(_that.dateId,_that.meals,_that.waterMl,_that.waterGoalMl,_that.caloriesBurned,_that.macros,_that.weightKg,_that.logStatus,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dateId,  Map<String, List<LoggedFoodEntry>> meals,  int waterMl,  int waterGoalMl,  double caloriesBurned,  MacroTotals macros,  double? weightKg,  String logStatus,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DailyNutritionLog():
return $default(_that.dateId,_that.meals,_that.waterMl,_that.waterGoalMl,_that.caloriesBurned,_that.macros,_that.weightKg,_that.logStatus,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dateId,  Map<String, List<LoggedFoodEntry>> meals,  int waterMl,  int waterGoalMl,  double caloriesBurned,  MacroTotals macros,  double? weightKg,  String logStatus,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DailyNutritionLog() when $default != null:
return $default(_that.dateId,_that.meals,_that.waterMl,_that.waterGoalMl,_that.caloriesBurned,_that.macros,_that.weightKg,_that.logStatus,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyNutritionLog extends DailyNutritionLog {
  const _DailyNutritionLog({required this.dateId,  Map<String, List<LoggedFoodEntry>> meals = const <String, List<LoggedFoodEntry>>{'breakfast' : <LoggedFoodEntry>[], 'lunch' : <LoggedFoodEntry>[], 'dinner' : <LoggedFoodEntry>[], 'snack' : <LoggedFoodEntry>[]}, this.waterMl = 0, this.waterGoalMl = 2500, this.caloriesBurned = 0.0, this.macros = const MacroTotals(), this.weightKg, this.logStatus = 'partial', required this.updatedAt}): _meals = meals,super._();
  factory _DailyNutritionLog.fromJson(Map<String, dynamic> json) => _$DailyNutritionLogFromJson(json);

@override final  String dateId;
 final  Map<String, List<LoggedFoodEntry>> _meals;
@override@JsonKey() Map<String, List<LoggedFoodEntry>> get meals {
  if (_meals is EqualUnmodifiableMapView) return _meals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_meals);
}

@override@JsonKey() final  int waterMl;
@override@JsonKey() final  int waterGoalMl;
@override@JsonKey() final  double caloriesBurned;
@override@JsonKey() final  MacroTotals macros;
@override final  double? weightKg;
@override@JsonKey() final  String logStatus;
@override final  String updatedAt;

/// Create a copy of DailyNutritionLog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyNutritionLogCopyWith<_DailyNutritionLog> get copyWith => __$DailyNutritionLogCopyWithImpl<_DailyNutritionLog>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyNutritionLogToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyNutritionLog&&(identical(other.dateId, dateId) || other.dateId == dateId)&&const DeepCollectionEquality().equals(other.meals, _meals)&&(identical(other.waterMl, waterMl) || other.waterMl == waterMl)&&(identical(other.waterGoalMl, waterGoalMl) || other.waterGoalMl == waterGoalMl)&&(identical(other.caloriesBurned, caloriesBurned) || other.caloriesBurned == caloriesBurned)&&(identical(other.macros, macros) || other.macros == macros)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.logStatus, logStatus) || other.logStatus == logStatus)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dateId,const DeepCollectionEquality().hash(_meals),waterMl,waterGoalMl,caloriesBurned,macros,weightKg,logStatus,updatedAt);
}

@override
String toString() {
    return 'DailyNutritionLog(dateId: $dateId, meals: $meals, waterMl: $waterMl, waterGoalMl: $waterGoalMl, caloriesBurned: $caloriesBurned, macros: $macros, weightKg: $weightKg, logStatus: $logStatus, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DailyNutritionLogCopyWith<$Res> implements $DailyNutritionLogCopyWith<$Res> {
  factory _$DailyNutritionLogCopyWith(_DailyNutritionLog value, $Res Function(_DailyNutritionLog) _then) = __$DailyNutritionLogCopyWithImpl;
@override @useResult
$Res call({
 String dateId, Map<String, List<LoggedFoodEntry>> meals, int waterMl, int waterGoalMl, double caloriesBurned, MacroTotals macros, double? weightKg, String logStatus, String updatedAt
});


@override $MacroTotalsCopyWith<$Res> get macros;

}
/// @nodoc
class __$DailyNutritionLogCopyWithImpl<$Res>
    implements _$DailyNutritionLogCopyWith<$Res> {
  __$DailyNutritionLogCopyWithImpl(this._self, this._then);

  final _DailyNutritionLog _self;
  final $Res Function(_DailyNutritionLog) _then;

/// Create a copy of DailyNutritionLog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dateId = null,Object? meals = null,Object? waterMl = null,Object? waterGoalMl = null,Object? caloriesBurned = null,Object? macros = null,Object? weightKg = freezed,Object? logStatus = null,Object? updatedAt = null,}) {
  return _then(_DailyNutritionLog(
dateId: null == dateId ? _self.dateId : dateId // ignore: cast_nullable_to_non_nullable
as String,meals: null == meals ? _self._meals : meals // ignore: cast_nullable_to_non_nullable
as Map<String, List<LoggedFoodEntry>>,waterMl: null == waterMl ? _self.waterMl : waterMl // ignore: cast_nullable_to_non_nullable
as int,waterGoalMl: null == waterGoalMl ? _self.waterGoalMl : waterGoalMl // ignore: cast_nullable_to_non_nullable
as int,caloriesBurned: null == caloriesBurned ? _self.caloriesBurned : caloriesBurned // ignore: cast_nullable_to_non_nullable
as double,macros: null == macros ? _self.macros : macros // ignore: cast_nullable_to_non_nullable
as MacroTotals,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,logStatus: null == logStatus ? _self.logStatus : logStatus // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of DailyNutritionLog
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MacroTotalsCopyWith<$Res> get macros {
  
  return $MacroTotalsCopyWith<$Res>(_self.macros, (value) {
    return _then(_self.copyWith(macros: value));
  });
}
}

// dart format on
